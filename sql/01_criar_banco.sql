/* =========================================================
   01 - Criação do banco de dados
   ---------------------------------------------------------
   Cria o banco 'Indicadores', que recebe a tabela
   dbo.indicadores (gravada pelo script Python) e as views
   de análise.
   ========================================================= */

IF DB_ID('Indicadores') IS NULL
    CREATE DATABASE Indicadores;
GO

USE Indicadores;
GO
