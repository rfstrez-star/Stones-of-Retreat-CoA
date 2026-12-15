-- Textes de l'addon en français et en anglais.
local _, ns = ...

local LOCALES = {
    fr = {
        TITLE = "Pierres de retraite", PREFIX = "Pierres",
        STONE = "Pierre de retraite : %s",
        OWNED = "Possédée", MISSING = "Manquante",
        ON_CHAR = "Sur le perso", ON_ACCOUNT = "Sur le compte",
        SUMMARY = "%d / %d possédées",
        SUMMARY2 = "Personnage : %d    Compte : %d    Total : %d",
        T_DEST = "Destination : %s",
        T_SPELL = "Apprise par ce personnage", T_ACCOUNT = "Dans la collection cosmétique du compte",
        T_NOT_CHAR = "Pas encore sur ce personnage : récupérez-la dans la collection cosmétique.",
        ALL = "Toutes", F_CHAR = "Perso", F_ACCOUNT = "Compte", F_MISSING = "Manquantes",
        MY_FACTION = "Ma faction seulement", FOR_FACTION = "Pierres utilisables par votre faction (%s) et neutres",
        ALLIANCE = "Alliance", HORDE = "Horde", NEUTRAL = "Neutres", NEUTRAL1 = "neutre",
        ONLY_A = "Utilisable uniquement par l'Alliance", ONLY_H = "Utilisable uniquement par la Horde",
        ANY = "Utilisable par tous",
        IN_BAGS = "Dans vos sacs ou votre banque (%d)", SEEN_ON = "Aussi sur : %s",
        LANG_BTN = "English", SCAN_BTN = "Analyser",
        SCANNED = "Analyse terminée : %d sur le personnage, %d sur le compte, %d au total.",
        BANK_TIP = "Ouvrez votre banque une fois pour que les pierres rangées en banque soient comptées.",
        NEW_STONE = "Nouvelle pierre de retraite repérée : %s",
        LANG_SET = "Langue réglée sur le français.", LANG_USAGE = "Usage : /pierres lang fr (français) ou /pierres lang en (anglais)",
        MM_HIDDEN = "Bouton de la minimap masqué.", MM_SHOWN = "Bouton de la minimap affiché.",
        TIP_LEFT = "Clic gauche : afficher / masquer", TIP_RIGHT = "Clic droit : résumé dans le chat",
        TIP_SHIFT = "Maj + clic : passer en anglais", TIP_DRAG = "Glisser : déplacer autour de la minimap",
        TIP_RESIZE = "Glisser pour redimensionner. Clic droit : taille par défaut.",
        CLICK_USE = "Clic : utiliser la pierre", COOLDOWN = "En recharge : encore %s", CLICK_DELIVER = "Clic : la récupérer depuis la collection cosmétique",
        DELIVERING = "Demande envoyée à la collection : %s",
        DELIVER_FAIL = "Impossible de la récupérer d'ici : ouvrez la collection cosmétique du jeu.",
        CANT_USE = "Cette pierre n'est pas utilisable par votre faction.",
        NOT_OWNED = "Vous ne possédez pas encore cette pierre.",
        DEBUG = "%s : objet %s, sacs %d, sort %s, collection %s",
        HELP = {
            "Commandes (/pierres, /pdr ou /retraite) :",
            "/pierres : afficher ou masquer la fenêtre",
            "/pierres info : résumé dans le chat",
            "/pierres manquantes : liste des pierres manquantes dans le chat",
            "/pierres scan : analyser les sacs (et la banque si elle est ouverte)",
            "/pierres lang fr | en : passer en français ou en anglais",
            "/pierres minimap : afficher ou masquer le bouton de la minimap",
            "/pierres debug : voir comment les pierres sont détectées (ajoutez un nom pour une seule pierre)",
        },
    },
    en = {
        TITLE = "Stones of Retreat", PREFIX = "Stones",
        STONE = "Stone of Retreat: %s",
        OWNED = "Owned", MISSING = "Missing",
        ON_CHAR = "On character", ON_ACCOUNT = "On account",
        SUMMARY = "%d / %d owned",
        SUMMARY2 = "Character: %d    Account: %d    Total: %d",
        T_DEST = "%s",
        T_SPELL = "Learned by this character", T_ACCOUNT = "In your account's Vanity collection",
        T_NOT_CHAR = "Not on this character yet: claim it from your Vanity collection.",
        ALL = "All", F_CHAR = "Character", F_ACCOUNT = "Account", F_MISSING = "Missing",
        MY_FACTION = "My faction only", FOR_FACTION = "Stones usable by your faction (%s) and neutral ones",
        ALLIANCE = "Alliance", HORDE = "Horde", NEUTRAL = "Neutral",
        ONLY_A = "Only usable by Alliance characters", ONLY_H = "Only usable by Horde characters",
        ANY = "Usable by everyone",
        IN_BAGS = "In your bags or bank (%d)", SEEN_ON = "Also on: %s",
        LANG_BTN = "Français", SCAN_BTN = "Scan",
        SCANNED = "Scan done: %d on this character, %d on the account, %d in total.",
        BANK_TIP = "Open your bank once so that stones kept in the bank are counted too.",
        NEW_STONE = "New Stone of Retreat found: %s",
        LANG_SET = "Language set to English.", LANG_USAGE = "Usage: /pierres lang en (English) or /pierres lang fr (French)",
        MM_HIDDEN = "Minimap button hidden.", MM_SHOWN = "Minimap button shown.",
        TIP_LEFT = "Left-click: show / hide the window", TIP_RIGHT = "Right-click: print a summary in chat",
        TIP_SHIFT = "Shift-click: switch to French", TIP_DRAG = "Drag: move around the minimap",
        TIP_RESIZE = "Drag to resize. Right-click to reset the size.",
        CLICK_USE = "Click: use the stone", COOLDOWN = "Cooldown: %s remaining", CLICK_DELIVER = "Click: claim it from your Vanity collection",
        DELIVERING = "Request sent to your Vanity collection: %s",
        DELIVER_FAIL = "Cannot claim it from here: open the game's Vanity collection.",
        CANT_USE = "Your faction cannot use this stone.",
        NOT_OWNED = "You do not own this stone yet.",
        DEBUG = "%s: item %s, bags %d, spell %s, collection %s",
        HELP = {
            "Commands (/pierres, /pdr or /retraite):",
            "/pierres - show or hide the window",
            "/pierres info - print a summary in chat",
            "/pierres missing - list the missing stones in chat",
            "/pierres scan - scan your bags (and bank if it is open)",
            "/pierres lang en | fr - switch between English and French",
            "/pierres minimap - show or hide the minimap button",
            "/pierres debug - show how stones are detected (add a name for a single stone)",
        },
    },
}

function ns.Lang()
    return (ns.db and ns.db.lang) or (GetLocale() == "frFR" and "fr" or "en")
end

function ns.L(key)
    return (LOCALES[ns.Lang()] or LOCALES.fr)[key] or LOCALES.fr[key]
end

-- Entoure un texte d'un code couleur : CoA_FR remplace les textes qui
-- correspondent exactement à un texte anglais connu. Avec le code couleur,
-- le texte ne correspond plus et n'est pas retraduit.
function ns.C(text, color)
    if not text or text:find("^|c") then return text end
    return "|cff" .. (color or "ffffff") .. text .. "|r"
end
