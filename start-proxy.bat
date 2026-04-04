@echo off
REM Cloud SQL Proxy startup script for Windows

cd C:\Projects\nepalibazzar

echo Starting Cloud SQL Proxy...
echo Instance: nepalibazzar-yorleek:us-central1:nepalibazzar-postgres
echo Port: 5432
echo.

REM Run Cloud SQL Proxy with correct v1 syntax
cloud-sql-proxy -instances=nepalibazzar-yorleek:us-central1:nepalibazzar-postgres=tcp:5432

pause
