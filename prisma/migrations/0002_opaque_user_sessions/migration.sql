-- Persist opaque sessions for browser and bearer-token clients.
CREATE TABLE "user_sessions" (
    "id" SERIAL NOT NULL,
    "usuario_id" INTEGER NOT NULL,
    "token_hash" CHAR(64) NOT NULL,
    "csrf_token" CHAR(43),
    "expira_en" TIMESTAMP(6) NOT NULL,
    "creado_en" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_sessions_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "user_sessions_token_hash_key" ON "user_sessions"("token_hash");
CREATE INDEX "user_sessions_usuario_id_idx" ON "user_sessions"("usuario_id");
CREATE INDEX "user_sessions_expira_en_idx" ON "user_sessions"("expira_en");

ALTER TABLE "user_sessions"
ADD CONSTRAINT "user_sessions_usuario_id_fkey"
FOREIGN KEY ("usuario_id") REFERENCES "usuarios"("id")
ON DELETE CASCADE ON UPDATE NO ACTION;
