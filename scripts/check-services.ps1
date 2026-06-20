<#
.SYNOPSIS
    Vérifie le statut des services Windows critiques (SQL Server, IIS, etc.).
.DESCRIPTION
    Ce script liste les services Windows courants et affiche leur statut.
    Il génère un fichier log avec les résultats.
.NOTES
    Auteur : Marc-André Pothema
    Date : 20/06/2026
    Version : 1.0
#>

# === PARTIE 1 : Définir les services à surveiller ===
# ----------------------------------------------------
# Ici, on liste les noms des services critiques qu'on veut vérifier.
# Ces noms sont **statiques** (ils ne changent pas à l'exécution).
$servicesToCheck = @(
    "SQLSERVERAGENT",  # Service SQL Server Agent
    "W3SVC",           # Service IIS (Web Server)
    "WinRM",           # Service de gestion à distance
    "Spooler",         # Service d'impression
    "LanmanServer"     # Service Serveur (partage de fichiers)
)

# === PARTIE 2 : Récupérer les services et leurs infos ===
# --------------------------------------------------------
# PowerShell : On utilise la commande `Get-Service` pour obtenir la liste des services.
# Cette commande retourne des **objets** (pas juste du texte).
$services = Get-Service -Name $servicesToCheck

# === PARTIE 3 : Filtrer les services critiques ===
# ------------------------------------------------
# On ne garde que les services qui sont en état "Running" ou "Stopped".
# PowerShell : On utilise une boucle `foreach` pour parcourir chaque service.
$criticalServices = foreach ($service in $services) {
    # On crée un objet personnalisé avec les infos qui nous intéressent.
    [PSCustomObject]@{
        Nom       = $service.Name
        DisplayName = $service.DisplayName
        Statut    = $service.Status
        StartType = $service.StartType
    }
}

# === PARTIE 4 : Afficher les résultats à l'écran ===
# ---------------------------------------------------
# PowerShell : `Write-Host` affiche du texte dans la console.
Write-Host "=== STATUT DES SERVICES CRITIQUES ===" -ForegroundColor Cyan
Write-Host "Date : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Yellow

# On parcourt chaque service et on affiche son statut.
foreach ($service in $criticalServices) {
    $color = if ($service.Statut -eq "Running") { "Green" } else { "Red" }
    Write-Host "$($service.DisplayName) : $($service.Statut)" -ForegroundColor $color
}

# === PARTIE 5 : Générer un fichier log ===
# ----------------------------------------
# PowerShell : `Out-File` écrit dans un fichier.
$logFilePath = "service-check-$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
$criticalServices | Out-File -FilePath $logFilePath -Encoding UTF8

Write-Host "Fichier log généré : $logFilePath" -ForegroundColor Green
