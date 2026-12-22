# Politique de confidentialité — Tournée Calendriers

Application Android `fr.mandarine.tourneecalendriers`, pour la tournée des calendriers des
sapeurs-pompiers. Mise à jour le 30 novembre 2026.

## Compte

L'appli ne demande ni adresse e-mail ni numéro de téléphone. Au premier lancement, elle crée un compte anonyme. Vos coéquipiers voient seulement le prénom que vous avez tapé. Un administrateur est enregistré avec le nom que lui donne le super administrateur et les centres de secours où il agit, lisibles par tout compte de l'appli : ses coéquipiers voient « admin » à côté de son prénom. Quand un administrateur termine l'année d'une campagne, l'identifiant de son compte et la date sont enregistrés avec cette année, lisibles par les membres du secteur et les administrateurs de son centre de secours ; rouvrir l'année les efface. Quand un administrateur met une rue « hors CS », l'identifiant de son compte et la date sont enregistrés avec la rue, lisibles par les administrateurs de son centre de secours qui gèrent ses rues ; rétablir la rue les efface. Si vous écrivez au développeur depuis Paramètres, votre messagerie lui envoie votre adresse e-mail ; elle sert seulement à vous répondre.

## Données enregistrées

Pour chaque rue du secteur : les numéros, leur place sur la carte, ce qui s'est passé à chaque porte (fait, refusé, personne, à repasser), le jour et l'heure où repasser, combien de calendriers la maison a pris, et le prénom de qui l'a noté. Quand un administrateur déplace une rue vers un autre secteur de son centre de secours, ce qui a été noté à chaque porte la suit, avec qui l'a noté : les membres du nouveau secteur le voient comme « un membre ». Pour chaque tournée validée : son début et sa fin, le nombre de maisons visitées, le nombre et le total des dons par moyen de paiement, et les calendriers offerts, sans le prénom de qui l'a faite. Un don n'est jamais lié à une maison en dehors du téléphone : avec chaque tournée validée est gardée la liste de ses dons, le moyen de paiement et le montant de chacun, sans maison, sans heure et sans membre, visible du secteur qui peut la corriger. Pendant une tournée, seul votre téléphone sait de quelle maison vient chaque don, pour le retirer de la tournée si la maison n'est finalement pas faite ; il l'oublie dès que la tournée est validée et ne l'envoie jamais. Quels numéros de chaque rue un secteur couvre, avec le numéro du secteur et son centre de secours, est visible des membres de tous les secteurs : cela évite que deux secteurs passent aux mêmes portes. Rien d'autre : pas de nom d'habitant, pas de note.

## Position

La position du téléphone sert seulement à vous placer sur la carte, quand vous touchez le bouton. Rien n'est sauvegardé en dehors de votre téléphone.

## Hébergement

Les secteurs sont stockés chez Google Firebase, dans l'Union européenne. Les cartes viennent d'OpenFreeMap et de l'IGN, les adresses de la Base Adresse Nationale : comme tout site web, ces services voient l'adresse IP du téléphone quand ils lui envoient des données.

## Suppression

Supprimer le secteur efface tout ce qu'il contient. Quand une nouvelle campagne commence, chaque secteur ne garde de ses années passées, en lecture seule, que la dernière où une tournée a été validée (ses rues et ses tournées), et toutes les autres sont effacées ; celle-ci l'est à son tour au début d'une campagne suivante, dès qu'une année plus récente a eu une tournée validée. Quitter un secteur, en être retiré ou le supprimer efface ses rues du téléphone à un prochain démarrage de l'appli avec du réseau. Désinstaller l'appli efface ce qui est sur le téléphone, y compris les dons d'une tournée pas encore validée, et rien n'en est copié dans la sauvegarde Android ; ce qui est partagé avec l'équipe reste jusqu'à la suppression du secteur.

## Contact

Pour toute question sur vos données, ou pour demander leur suppression : mandarinetech.dev@gmail.com
