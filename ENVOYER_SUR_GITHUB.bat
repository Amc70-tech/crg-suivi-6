@echo off
title CEG-Suivi - Envoi GitHub
cd /d "%~dp0"

echo.
echo ============================================
echo   CEG-Suivi - Envoi sur GitHub
echo ============================================
echo.

echo Etape 1/5 : Nettoyage...
if exist ".git" rmdir /s /q ".git"
echo   OK

echo.
echo Etape 2/5 : Initialisation Git...
git init
git config user.name "CEG"
git config user.email "ceg@example.com"
echo   OK

echo.
echo Etape 3/5 : Commit...
git add -A
git commit -m "CEG-Suivi corrige"
git branch -M main
echo   OK

echo.
echo ============================================
echo   ETAPE IMPORTANTE
echo ============================================
echo.
echo 1. Allez sur https://github.com/new
echo 2. Creez un depot VIDE (ne cochez RIEN)
echo 3. Copiez l'URL (ex: https://github.com/moncompte/ceg-suivi.git)
echo.
echo Collez l'URL ci-dessous :
set /p DEPOT=URL : 

if "%DEPOT%"=="" (
  echo ERREUR : aucune URL.
  pause
  exit /b 1
)

echo.
echo Etape 4/5 : Configuration remote...
git remote remove origin 2>nul
git remote add origin "%DEPOT%"
echo   OK

echo.
echo Etape 5/5 : Push vers GitHub...
echo (Une fenetre de connexion peut s'ouvrir)
echo.
git push -u origin main --force 2>&1

echo.
echo ============================================
if errorlevel 1 (
  echo   ECHEC !
  echo.
  echo Verifiez :
  echo 1. L'URL est correcte
  echo 2. Le depot existe sur GitHub
  echo 3. Vous etes connecte a GitHub
  echo.
  pause
  exit /b 1
) else (
  echo   SUCCES !
  echo.
  echo Allez sur GitHub - onglet Actions
  echo.
  pause
)