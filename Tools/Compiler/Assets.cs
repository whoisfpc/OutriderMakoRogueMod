using UndertaleModLib;
using UndertaleModLib.Models;
using UndertaleModLib.Util;

namespace Rogue;

public sealed partial class Module
{
    readonly List<Action<UndertaleData>> assetChecks = [];

    // One horizontal PNG strip per texture. Append only, preserving original indices.
    public void AddStrip(string file, string name, int frames, int fps)
    {
        var image = GMImage.FromPng(File.ReadAllBytes(file), true);
        if (frames < 1 || fps < 1 || image.Width % frames != 0 ||
            image.Width < frames || image.Height < 1 || data.Sprites.Any(s => s.Name.Content == name))
            throw new InvalidDataException("Invalid strip or duplicate sprite: " + name);
        ushort width = checked((ushort)(image.Width / frames));
        ushort height = checked((ushort)image.Height);
        var group = data.TextureGroupInfo.Single(g => g.Name.Content == "Default");
        var page = new UndertaleEmbeddedTexture { Name = new($"Texture {data.EmbeddedTextures.Count}") };
        page.TextureData.Image = image;
        data.EmbeddedTextures.Add(page);
        group.TexturePages.Add(new() { Resource = page });
        var sprite = new UndertaleSprite {
            Name = data.Strings.MakeString(name), Width = width, Height = height,
            MarginRight = width - 1, MarginBottom = height - 1,
            IsSpecialType = true, SVersion = 3, GMS2PlaybackSpeed = fps
        };
        for (int i = 0; i < frames; i++)
        {
            var item = new UndertaleTexturePageItem {
                Name = new($"PageItem {data.TexturePageItems.Count}"), TexturePage = page,
                SourceX = checked((ushort)(width * i)),
                SourceWidth = width, TargetWidth = width, BoundingWidth = width,
                SourceHeight = height, TargetHeight = height, BoundingHeight = height
            };
            data.TexturePageItems.Add(item);
            sprite.Textures.Add(new() { Texture = item });
        }
        data.Sprites.Add(sprite);
        group.Sprites.Add(new() { Resource = sprite });
        assetChecks.Add(output => {
            var s = output.Sprites.Single(x => x.Name.Content == name);
            var g = output.TextureGroupInfo.Single(x => x.Name.Content == "Default");
            var texture = s.Textures[0].Texture.TexturePage;
            if (s.Width != width || s.Height != height || s.Textures.Count != frames ||
                s.GMS2PlaybackSpeed != fps || !g.Sprites.Any(x => x.Resource == s) ||
                !g.TexturePages.Any(x => x.Resource == texture) ||
                !texture.TextureData.Image.ToSpan().SequenceEqual(image.ToSpan()))
                throw new InvalidDataException("Sprite round trip failed: " + name);
            for (int i = 0; i < frames; i++)
            {
                var item = s.Textures[i].Texture;
                if (item.TexturePage != texture || item.SourceX != i * width ||
                    item.SourceWidth != width || item.SourceHeight != height)
                    throw new InvalidDataException($"Bad frame {name}[{i}]");
            }
        });
    }

    public void AddGuiObject(string name, string sprite, string drawFile)
    {
        if (data.GameObjects.Any(o => o.Name.Content == name))
            throw new InvalidDataException("Duplicate object: " + name);
        data.GameObjects.Add(new UndertaleGameObject {
            Name = data.Strings.MakeString(name), Visible = true,
            Sprite = data.Sprites.Single(s => s.Name.Content == sprite)
        });
        string entry = $"gml_Object_{name}_Draw_64";
        Patch.AutoCreateAssets = true;
        try { Patch.QueueReplace(entry, Gml(drawFile)); }
        finally { Patch.AutoCreateAssets = false; }
        assetChecks.Add(output => {
            var obj = output.GameObjects.Single(o => o.Name.Content == name);
            var draw = obj.Events[8].Single(e => e.EventSubtype == 64);
            if (!obj.Visible || obj.Sprite.Name.Content != sprite || draw.Actions.Single().CodeId.Name.Content != entry)
                throw new InvalidDataException("Broken GUI object: " + name);
        });
    }
}
