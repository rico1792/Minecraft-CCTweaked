# Minecraft-CCTweaked
code pour l'odinateur de CC Tweaked

## Matieres premieres AE2

`matieres.lua` affiche les quantites des 18 matieres demandees dans un
reseau Applied Energistics 2. Il faut CC:Tweaked et Advanced Peripherals,
avec un ME Bridge relie a l'ordinateur et a un reseau ME alimente.

Copiez `matieres.lua` sur l'ordinateur, puis lancez `matieres`. L'affichage
est actualise toutes les 5 secondes ; utilisez les fleches haut et bas si
l'ecran est trop petit, et Ctrl+T pour quitter. Les grands nombres sont
abreges, avec la quantite exacte entre parentheses. Une erreur de connexion
ou de lecture est affichee a la place des quantites et la lecture est retentee.

Le programme compte les objets `raw_iron`, `raw_copper`, `raw_gold` et
`raw_<metal>` pour les metaux des mods, quel que soit leur namespace, ainsi
que les objets vanilla charbon, redstone, lapis, emeraude, diamant et quartz.
Les lingots, blocs de minerai et blocs de matiere brute ne sont pas comptes.
Les objets de meme nom provenant de plusieurs mods sont additionnes.
Si votre modpack utilise d'autres identifiants (par exemple pour l'antimoine
ou le titane), modifiez la liste `materials` au debut du fichier : indiquez
soit le nom apres les deux-points pour accepter tous les mods, soit un
identifiant complet comme `modid:nom_objet` pour limiter le comptage a un mod.
Plusieurs identifiants peuvent etre indiques pour une meme matiere.

Compatible avec l'API historique `meBridge.listItems()` et l'API recente
`me_bridge.getItems({})` d'Advanced Peripherals.
