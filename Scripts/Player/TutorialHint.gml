if (text_id == 13140) {
    var _lang = global.system_setting.language;
    rogueManualLabel = _lang == 2 ? "手动撒赤蜜" : (_lang == 1 ? "Apply nectar manually" : "手動で赤蜜かけ");
    rogueQuickLabel = _lang == 2 ? "飞扑撒蜜" : (_lang == 1 ? "Pounce and apply nectar" : "飛びつき赤蜜かけ");
    rogueQuickSuccess = _lang == 2 ? "飞扑撒蜜 成功！" : (_lang == 1 ? "Pounce and apply nectar - Success!" : "飛びつき赤蜜かけ 成功！");
    var _hint = "#img_jump#でジャンプし、空中で敵を狙って#img_interact#で飛びつきと赤蜜かけ。続けて#img_attack_main#で天誅攻撃。";
    if (global.system_setting.language == 1)
        _hint = "Jump #img_jump#, aim at an enemy and tap #img_interact# to pounce and apply nectar. Then #img_attack_main# to smite.";
    if (global.system_setting.language == 2)
        _hint = "按#img_jump#跳跃，空中瞄准敌人按#img_interact#飞扑到头顶并自动撒蜜，再按#img_attack_main#发动天诛攻击。";
    rogueHint = new RichTextWithLF(id, _hint, area_x, 276, line_h, area_w, 16777215, false);
}
