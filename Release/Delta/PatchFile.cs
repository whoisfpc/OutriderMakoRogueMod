using System.Security.Cryptography;

namespace Rogue.Delta;

public static class PatchFile
{
    const long MaxSize = 512L * 1024 * 1024;

    static byte[] Hash(Stream file)
    {
        file.Position = 0;
        var hash = SHA256.HashData(file);
        file.Position = 0;
        return hash;
    }

    static void Require(bool valid, string message)
    {
        if (!valid) throw new InvalidDataException(message);
    }

    // Keep a failed or interrupted write away from both the original and the destination.
    static void Publish(string path, Action<FileStream> write)
    {
        string dest = Path.GetFullPath(path);
        if (File.Exists(dest)) throw new IOException("Destination already exists");
        string temp = dest + "." + Guid.NewGuid().ToString("N") + ".tmp";
        var output = new FileStream(temp, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None);
        try
        {
            using (output) write(output);
            File.Move(temp, dest);
        }
        catch
        {
            File.Delete(temp);
            throw;
        }
    }

    public static void Create(string basis, string target, string patch)
    {
        using var source = File.OpenRead(basis);
        using var game = File.OpenRead(target);
        Require(source.Length <= MaxSize && game.Length <= MaxSize, "File too large");
        Publish(patch, output => {
            output.Write("OMD1"u8);
            output.Write(Hash(source));
            output.Write(Hash(game));
            using var header = new BinaryWriter(output, System.Text.Encoding.UTF8, leaveOpen: true);
            header.Write(game.Length);
            Residual.Create(source, game, output);
        });
    }

    // The installer must supply the expected patch hash from a trusted release.
    public static void Apply(string basis, string patch, string patchHash, string destination)
    {
        using var delta = File.OpenRead(patch);
        Apply(basis, delta, patchHash, destination);
    }

    public static void Apply(string basis, Stream delta, string patchHash, string destination)
    {
        using var source = File.OpenRead(basis);
        Require(source.Length <= MaxSize && delta.Length <= MaxSize, "File too large");
        Require(Hash(delta).AsSpan().SequenceEqual(Convert.FromHexString(patchHash)), "Wrong patch hash");
        using var header = new BinaryReader(delta);
        Require(header.ReadBytes(4).AsSpan().SequenceEqual("OMD1"u8), "Unknown patch format");
        Require(header.ReadBytes(32).SequenceEqual(Hash(source)), "Wrong original data");
        byte[] expected = header.ReadBytes(32);
        long size = header.ReadInt64();
        Require(size is >= 8 and <= MaxSize, "Invalid output size");
        Publish(destination, output => {
            Residual.Apply(source, delta, output, size);
            output.Flush(true);
            Require(output.Length == size && Hash(output).SequenceEqual(expected), "Wrong restored data");
        });
    }
}
