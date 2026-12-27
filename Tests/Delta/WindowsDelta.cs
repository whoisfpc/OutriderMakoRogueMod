using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

namespace Rogue.Delta;

// No PE transforms, legacy patch formats or executable payloads.
public static class WindowsDelta
{
    [StructLayout(LayoutKind.Sequential)]
    private struct Input
    {
        public IntPtr Data;
        public nuint Size;
        public int Editable;
    }

    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [DllImport("msdelta.dll", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
    private static extern bool CreateDeltaW(long types, long set, long reset,
        string source, string target, IntPtr sourceOptions, IntPtr targetOptions,
        Input options, in long timestamp, uint hashAlgorithm, string patch);

    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [DllImport("msdelta.dll", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
    private static extern bool ApplyDeltaW(long flags, string source, string patch, string output);

    // The default MSDelta input limit rejects this 99 MB pair. Tests use verified local files only.
    const long LargeFiles = 0x20000;

    public static void Create(string source, string target, string patch)
    {
        long timestamp = DateTime.UnixEpoch.ToFileTimeUtc();
        if (!CreateDeltaW(1, LargeFiles, 0, source, target, IntPtr.Zero, IntPtr.Zero, default, in timestamp, 0, patch))
            throw new Win32Exception(Marshal.GetLastWin32Error());
    }

    public static void Apply(string source, string patch, string output)
    {
        if (!ApplyDeltaW(LargeFiles, source, patch, output))
            throw new Win32Exception(Marshal.GetLastWin32Error());
    }
}
