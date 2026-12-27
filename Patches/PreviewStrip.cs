using System.Drawing;
using System.Drawing.Imaging;

namespace Rogue;

public sealed partial class Module
{
    void PreviewStrip(string draw)
    {
        string path = Path.Combine(root, "Build", "qa-strip.png");
        using (var image = new Bitmap(32, 16))
        {
            for (int y = 0; y < 16; y++)
            for (int x = 0; x < 16; x++)
            {
                int distance = Math.Abs(x - 8) + Math.Abs(y - 8);
                if (distance <= 7) image.SetPixel(x, y, Color.Red);
                if (distance <= 5) image.SetPixel(x + 16, y, Color.Lime);
            }
            image.Save(path, ImageFormat.Png);
        }
        AddStrip(path, "spr_rogue_qa", 2, 10);
        AddGuiObject("o_rogue_qa", "spr_rogue_qa", draw);
    }
}
