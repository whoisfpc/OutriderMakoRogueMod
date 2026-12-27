using System.Buffers.Binary;
using System.IO.Compression;
using System.Text;

namespace Rogue.Delta;

internal static class Residual
{
    const int Block = 4096;

    // Prefer the current alignment. Search locally after insertions in CODE or TXTR.
    // Ambiguous anchors are skipped. A miss affects patch size, never correctness.
    static int FindOffset(ReadOnlySpan<byte> source, ReadOnlySpan<byte> target, int guess)
    {
        const int anchor = 32, radius = 256 * 1024;
        int start = Math.Max(0, guess - radius);
        int end = Math.Min(source.Length, guess + radius + target.Length);
        for (int i = 0; i + anchor <= target.Length; i += Block / 4)
        {
            var key = target.Slice(i, anchor);
            if (guess + i + anchor <= source.Length && source.Slice(guess + i, anchor).SequenceEqual(key))
                break;
            if (key.IndexOfAnyExcept(key[0]) < 0 || start + i >= end) continue;
            var area = source[(start + i)..end];
            int pos = area.IndexOf(key);
            if (pos < 0) continue;
            int candidate = start + pos;
            if (candidate + target.Length <= source.Length &&
                (source.Slice(candidate, target.Length).SequenceEqual(target) ||
                 area[(pos + anchor)..].IndexOf(key) < 0)) return candidate;
        }
        return guess;
    }

    // Pointers in data.win often move by a constant number of bytes.
    static void Combine(Span<byte> block, ReadOnlySpan<byte> source, bool add)
    {
        int n = Math.Min(block.Length, source.Length);
        int i = 0;
        for (; i + 4 <= n; i += 4)
        {
            uint a = BinaryPrimitives.ReadUInt32LittleEndian(block[i..]);
            uint b = BinaryPrimitives.ReadUInt32LittleEndian(source[i..]);
            BinaryPrimitives.WriteUInt32LittleEndian(block[i..], unchecked(add ? a + b : a - b));
        }
        for (; i < n; i++)
            block[i] = unchecked((byte)(add ? block[i] + source[i] : block[i] - source[i]));
    }

    static IEnumerable<(uint Id, int Start, int Length)> Chunks(Stream input)
    {
        using var reader = new BinaryReader(input, Encoding.UTF8, leaveOpen: true);
        if (reader.ReadUInt32() != 0x4D524F46 || reader.ReadInt32() != input.Length - 8)
            throw new InvalidDataException("Invalid GameMaker FORM");
        yield return (0, 0, 8);
        while (input.Position < input.Length)
        {
            int start = checked((int)input.Position);
            uint id = reader.ReadUInt32();
            int size = reader.ReadInt32();
            if (id == 0 || size < 0 || size > input.Length - input.Position)
                throw new InvalidDataException("Invalid chunk");
            input.Position += size;
            yield return (id, start, size + 8);
        }
    }

    public static void Create(Stream source, Stream target, Stream patch)
    {
        var offsets = Chunks(source).ToDictionary(c => c.Id, c => c.Start);
        var chunks = Chunks(target).ToArray();
        byte[] basis = new byte[checked((int)source.Length)], buffer = new byte[Block];
        source.Position = target.Position = 0;
        source.ReadExactly(basis);
        using var writer = new BinaryWriter(new BrotliStream(patch, CompressionLevel.Optimal, leaveOpen: true));
        foreach (var chunk in chunks)
        {
            int offset = offsets.GetValueOrDefault(chunk.Id, basis.Length);
            int remaining = chunk.Length;
            while (remaining > 0)
            {
                int n = Math.Min(remaining, Block);
                var block = buffer.AsSpan(0, n);
                int position = (int)target.Position;
                target.ReadExactly(block);
                offset = FindOffset(basis, block, offset);
                var old = basis.AsSpan(offset, Math.Min(n, basis.Length - offset));
                bool copy = block.SequenceEqual(old);
                writer.Write((short)(copy ? -n : n));
                writer.Write(offset - position);
                if (!copy)
                {
                    Combine(block, old, false);
                    writer.Write(block);
                }
                remaining -= n;
                offset += old.Length;
            }
        }
    }

    public static void Apply(Stream source, Stream patch, Stream output, long size)
    {
        using var reader = new BinaryReader(new BrotliStream(patch, CompressionMode.Decompress, leaveOpen: true));
        byte[] buffer = new byte[Block], original = new byte[Block];
        while (size > 0)
        {
            int count = reader.ReadInt16();
            int n = Math.Abs(count);
            long offset = output.Position + reader.ReadInt32();
            if (n < 1 || n > Block || n > size || offset < 0 || offset > source.Length)
                throw new InvalidDataException("Invalid delta record");
            if (source.Position != offset) source.Position = offset;
            var block = buffer.AsSpan(0, n);
            if (count < 0) source.ReadExactly(block);
            else
            {
                reader.BaseStream.ReadExactly(block);
                var old = original.AsSpan(0, (int)Math.Min(n, source.Length - offset));
                source.ReadExactly(old);
                Combine(block, old, true);
            }
            output.Write(block);
            size -= n;
        }
        if (reader.BaseStream.ReadByte() != -1) throw new InvalidDataException("Excess delta records");
    }
}
