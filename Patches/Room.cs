using System.Text.RegularExpressions;

namespace Rogue;

public sealed partial class Module
{
    static readonly Dictionary<string, int> Orders = new()
    {
        ["rekishi"] = 2, ["iwato"] = 5, ["korou"] = 6, ["yama"] = 9,
        ["yamino"] = 11, ["kaede"] = 14, ["haka"] = 17, ["numa"] = 20, ["miya"] = 21
    };

    (string Target, int Order) ResolveRoom(string room, bool smoke)
    {
        if (string.IsNullOrEmpty(room) || (smoke && room == "rm_title")) return ("-1", 0);
        var match = Regex.Match(room, @"^rm_([a-z]+)([0-9]{2}|_boss)$");
        var level = data.Rooms.SingleOrDefault(r => r.Name.Content == room);
        int order;
        if (room == "rm_test" || Regex.IsMatch(room, @"^rm_tuto(0[0-9]|10)\z"))
            order = 0; // Avoid the boss-route music override in practice rooms.
        else if (!match.Success || !Orders.TryGetValue(match.Groups[1].Value, out order))
            throw new InvalidDataException("Unsupported room: " + room);
        if (level == null || !level.GameObjects.Any(o => o.ObjectDefinition?.Name.Content == "oDev_start_loc"))
            throw new InvalidDataException("Unsupported room: " + room);
        return (room, order);
    }
}
