# Stones of Retreat / Pierres de retraite by Strez (CoA)

Addon World of Warcraft pour **Ascension – Conquest of Azeroth** (client 3.3.5a, Interface 30300).

Il liste les **pierres de retraite** utilisables par votre faction (et les neutres) et indique, pour chacune, si elle est sur votre personnage, seulement dans la collection cosmétique du compte, ou manquante.

![Fenêtre de l'addon Pierres de retraite en jeu](images/apercu.jpg)

## Fonctionnalités

- Liste des pierres de retraite de votre faction et des pierres neutres, rangées par groupe.
- Les pierres des extensions pas encore ouvertes (Outreterre, Norfendre) sont **dans un groupe à part** en bas de la liste et ne comptent pas dans les totaux.
- Trois états pour chaque pierre :
  - **Sur le perso** (vert) : apprise par ce personnage, ou dans ses sacs ou sa banque ;
  - **Sur le compte** (jaune) : dans la collection cosmétique du compte, pas encore sur ce personnage ;
  - **Manquante** (rouge).
- Filtres **Toutes / Perso / Compte / Manquantes**.
- **Clic sur une pierre** : l'utiliser si elle est sur le personnage, ou la récupérer depuis la collection cosmétique si elle n'est que sur le compte. **Maj + clic** : lien dans le chat.
- **Minuteur de recharge** : une pierre en recharge affiche le temps restant à la place de son état.
- Infobulle : destination, faction, état, et autres personnages du compte qui l'ont.
- Fenêtre déplaçable et **redimensionnable** (poignée en bas à droite, clic droit pour la taille par défaut), liste avec **barre de défilement** et molette.
- Bouton autour de la minimap : **clic gauche** fenêtre, **clic droit** résumé, **Maj + clic** choix de la langue, **glisser** pour le déplacer.
- Interface en **sept langues** : français, anglais, allemand, espagnol, russe, italien et portugais, noms de lieux compris. Le bouton en bas à droite de la fenêtre ouvre le menu des langues. En automatique, l'addon suit la langue de CoA Translate, sinon celle du jeu.

![Infobulle d'une pierre et menu des langues](images/details-fr.jpg)

![La fenêtre de l'addon dans les sept langues](images/langues-fr.jpg)

## Installation

1. Téléchargez **[PierresRetraite.zip](https://github.com/rfstrez-star/Stones-of-Retreat-CoA/raw/main/PierresRetraite.zip)** (fichier `PierresRetraite.zip` à la racine du dépôt).
2. Décompressez-le dans le dossier des addons du jeu, par exemple `D:\ascension\CoA\Jeu\Interface\AddOns\`.
3. Vérifiez que vous obtenez `Interface\AddOns\PierresRetraite\PierresRetraite.toc`.
4. Lancez le jeu et cochez **Pierres de retraite by Strez** dans la liste des addons.
5. Tapez `/pierres` ou cliquez sur le bouton de la minimap.

> **Important :** le dossier doit s'appeler exactement `PierresRetraite`. N'utilisez pas le bouton **Code → Download ZIP** de GitHub : il donne un dossier en trop et l'addon n'apparaît pas.

## Commandes

| Commande | Effet |
| --- | --- |
| `/pierres`, `/pdr` ou `/retraite` | Afficher ou masquer la fenêtre |
| `/pierres info` | Résumé dans le chat |
| `/pierres manquantes` | Pierres manquantes sur ce personnage, dans le chat |
| `/pierres scan` | Analyser les sacs (et la banque si elle est ouverte) |
| `/pierres lang fr` (ou `en`, `de`, `es`, `ru`, `it`, `pt`, `auto`) | Changer la langue |
| `/pierres minimap` | Afficher ou masquer le bouton de la minimap |
| `/pierres debug [nom]` | Voir comment les pierres sont détectées |

## Bon à savoir

- Ouvrez votre banque une fois pour que les pierres rangées en banque soient comptées.
- L'état « compte » vient de la collection cosmétique du jeu. Chaque personnage doit se connecter une fois pour apparaître dans « Aussi sur ».
- Les données sont enregistrées dans `WTF\Account\<compte>\SavedVariables\PierresRetraite.lua`.

## English

![Stones of Retreat window in game](images/apercu-en.jpg)

**Stones of Retreat by Strez** lists the Stones of Retreat usable by your faction (and neutral ones) on Ascension – Conquest of Azeroth (client 3.3.5a), and shows whether each one is on your character, only in your account's Vanity collection, or missing.

- **Install:** download **[PierresRetraite.zip](https://github.com/rfstrez-star/Stones-of-Retreat-CoA/raw/main/PierresRetraite.zip)** and extract it into `Interface\AddOns`. You must end up with `Interface\AddOns\PierresRetraite\PierresRetraite.toc`.
- **Click a stone** to use it, or to claim it from your Vanity collection. Shift-click links it in chat.
- Stones for expansions that are not open yet (Outland, Northrend) sit in **their own group** at the bottom of the list and are not counted in the totals.
- A stone on cooldown shows the time left instead of its status.
- **Languages:** English, French, German, Spanish, Russian, Italian and Portuguese, place names included. Use the button at the bottom right of the window, shift-click the minimap button, or type `/pierres lang en` (`fr`, `de`, `es`, `ru`, `it`, `pt`, `auto`). In automatic mode the addon follows CoA Translate's language, or else the game's.
- **Commands:** `/pierres`, `/pdr` or `/retraite` toggles the window. Type `/pierres help` for the full list.

![The addon window in all seven languages](images/langues-en.jpg)

---

## Contact & autres addons / Contact & other addons

- **Contact :** [addons.coa.strez@gmail.com](mailto:addons.coa.strez@gmail.com)
- **Nos addons CoA / Our CoA addons:**
  - [Stones of Retreat CoA](https://github.com/rfstrez-star/Stones-of-Retreat-CoA) : pierres de retraite / Stones of Retreat
  - [CoA Translate by Strez](https://github.com/rfstrez-star/CoA-Traduction-FR-By-Strez) : traduction du jeu (FR, DE, ES, RU, IT, PT) / game translation
  - [Bazaar Token / Jetons du Bazar](https://github.com/rfstrez-star/Jetons-du-Bazar-CoA) : suivi des jetons du Bazar / Bazaar token tracker
  - [Tous les dépôts / All repositories](https://github.com/rfstrez-star?tab=repositories)
