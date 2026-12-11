# ==========================================================
#  Dockerfile - Projet final Docker & Jenkins
#  Auteur : YOUNSI Yanis
#  But    : créer un environnement Python prêt à exécuter
#           le script sum.py (addition de deux nombres)
# ==========================================================

# ÉTAPE 1 - Choisir l'image de base
# On part d'une image officielle qui contient déjà Python 3.13.
# "alpine" = version légère de Linux, donc une image plus petite et plus rapide à télécharger.
FROM python:3.13.0-alpine3.20

# ÉTAPE 2 - Indiquer l'auteur de l'image (information facultative)
LABEL maintainer="YOUNSI Yanis"

# ÉTAPE 3 - Créer le dossier de travail /app dans le conteneur
# Toutes les commandes suivantes s'exécuteront à partir de ce dossier.
WORKDIR /app

# ÉTAPE 4 - Copier le script depuis le PC vers le conteneur
# sum.py (sur le PC)  -->  /app/sum.py (dans le conteneur)
COPY sum.py /app/sum.py

# ÉTAPE 5 - Garder le conteneur allumé
# Un conteneur s'arrête dès que sa commande principale se termine.
# "tail -f /dev/null" attend sans fin, donc le conteneur reste actif.
# Jenkins pourra ainsi lancer sum.py dedans plusieurs fois avec "docker exec".
CMD ["tail", "-f", "/dev/null"]
