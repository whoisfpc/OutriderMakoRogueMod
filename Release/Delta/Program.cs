using Rogue.Delta;

try
{
    switch (args)
    {
        case ["create", var original, var target, var patch]:
            PatchFile.Create(original, target, patch);
            break;
        case ["apply", var basis, var delta, var hash, var output]:
            PatchFile.Apply(basis, delta, hash, output);
            break;
        default:
            Console.Error.WriteLine("create ORIGINAL TARGET PATCH | apply ORIGINAL PATCH PATCH_SHA256 OUTPUT");
            return 2;
    }
    return 0;
}
catch (Exception error) when (error is IOException or InvalidDataException or FormatException or UnauthorizedAccessException or ArgumentException)
{
    Console.Error.WriteLine(error.Message);
    return 1;
}
