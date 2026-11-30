import os
import shutil
import re
from datetime import datetime

CONFIG_FILE = "openpartiesandclaims-server.toml"

# Liste exacte des options à retirer pour les mobs et les spawners
OPTIONS_TO_REMOVE = [
    '"claims.protection.exceptions.platesByMobs"',
    '"claims.protection.exceptions.tripwireByMobs"',
    '"claims.protection.exceptions.entitiesByMobs"',
    '"claims.protection.exceptions.netherPortalsMobs"',
    '"claims.protection.exceptions.itemTossMobs"',
    '"claims.protection.exceptions.itemPickupMobs"',
    '"claims.protection.exceptions.mobLoot"',
    '"claims.protection.exceptions.naturalSpawnHostile"',
    '"claims.protection.exceptions.naturalSpawnFriendly"',
    '"claims.protection.exceptions.spawnersHostile"',
    '"claims.protection.exceptions.spawnersFriendly"'
]

def patch_config():
    if not os.path.exists(CONFIG_FILE):
        print(f"Erreur : Le fichier {CONFIG_FILE} est introuvable dans le répertoire courant.")
        return

    # 1. Création de la sauvegarde horodatée
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    backup_file = f"{CONFIG_FILE}.{timestamp}.bak"
    shutil.copy2(CONFIG_FILE, backup_file)
    print(f"[+] Sauvegarde créée : {backup_file}")

    # 2. Lecture du fichier
    with open(CONFIG_FILE, 'r', encoding='utf-8') as f:
        content = f.read()

    # 3. Suppression des chaînes de caractères
    for option in OPTIONS_TO_REMOVE:
        content = content.replace(option, "")

    # 4. Nettoyage de la syntaxe TOML (virgules en double ou mal placées)
    content = re.sub(r',\s*,', ',', content)  # Supprime les doubles virgules
    content = re.sub(r'\[\s*,', '[', content) # Supprime une virgule en début de liste
    content = re.sub(r',\s*\]', ']', content) # Supprime une virgule en fin de liste

    # 5. Écriture du nouveau fichier
    with open(CONFIG_FILE, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"[+] Patch appliqué avec succès sur {CONFIG_FILE}.")

if __name__ == "__main__":
    patch_config()
