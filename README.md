<div align="center">
<img width="1200" height="475" alt="GHBanner" src="https://github.com/user-attachments/assets/0aa67016-6eaf-458a-adb2-6e31a0763ed6" />
</div>

# Run and deploy your AI Studio app

This contains everything you need to run your app locally.

View your app in AI Studio: https://ai.studio/apps/728b75c0-be18-44cd-af77-783001dce24d

## Run Locally

**Prerequisites:**  Node.js


1. Install dependencies:
   `npm install`
2. Set the `GEMINI_API_KEY` in [.env.local](.env.local) to your Gemini API key
3. Run the app:
   `npm run dev`

## PostgreSQL y Prisma

Configura `DATABASE_URL` en `.env` y consulta [PRISMA.md](PRISMA.md) para validar el modelo, generar el cliente, crear una base nueva, cargar registros de muestra o restaurar `bakup12nov.sql`.

codex resume 01a1d15f-b54f-72d0-a044-33b422bd07a0