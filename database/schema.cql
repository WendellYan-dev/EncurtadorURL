-- Encurtador de URL: modelo de dados (Cassandra 5.0)
--
-- Cada tabela responde a uma consulta do sistema. O Cassandra não tem chave
-- estrangeira, UNIQUE nem NOT NULL, então a aplicação garante essas regras.
-- Os termos usados aqui estão definidos em GLOSSARY.md.

-- replication_factor 1 atende um único servidor. Com 3 ou mais nós, use 3.
CREATE KEYSPACE IF NOT EXISTS url_shortener
    WITH replication = {'class': 'NetworkTopologyStrategy', 'replication_factor': 1};

-- ---------------------------------------------------------------------------
-- links_by_code: abrir um link a partir do código
--
-- É a fonte da verdade do link e o único lugar que guarda a situação (status).
--
-- status:
--   ACTIVE    no ar
--   DISABLED  tirado do ar pelo dono, que pode reativar
--   BLOCKED   tirado do ar por um administrador, e só ele libera (volta como DISABLED)
--
-- expires_at nulo significa que o link não expira. "Expirado" não é um status:
-- é calculado no acesso. Não use TTL aqui, porque ele apagaria o registro.
--
-- Abrir:
--   SELECT destination_url, status, expires_at FROM links_by_code WHERE code = ?;
--
-- Criar (se o código já existir, nada é gravado e a aplicação pega outro ID):
--   INSERT INTO links_by_code (code, destination_url, user_id, status, created_at, expires_at)
--   VALUES (?, ?, ?, 'ACTIVE', ?, ?) IF NOT EXISTS;
--
-- Toda mudança de status usa IF, para o dono nunca desfazer um bloqueio:
--   Desativar: UPDATE links_by_code SET status = 'DISABLED' WHERE code = ?
--              IF user_id = ? AND status = 'ACTIVE';
--   Reativar:  UPDATE links_by_code SET status = 'ACTIVE' WHERE code = ?
--              IF user_id = ? AND status = 'DISABLED';
--   Bloquear:  UPDATE links_by_code SET status = 'BLOCKED' WHERE code = ? IF EXISTS;
--   Liberar:   UPDATE links_by_code SET status = 'DISABLED' WHERE code = ?
--              IF status = 'BLOCKED';
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS url_shortener.links_by_code (
    code            text,
    destination_url text,
    user_id         uuid,
    status          text,
    created_at      timestamp,
    expires_at      timestamp,
    PRIMARY KEY (code)
);

-- ---------------------------------------------------------------------------
-- links_by_user: listar os links de um usuário, do mais novo ao mais antigo
--
-- Repete apenas dados que nunca mudam, por isso não precisa ser sincronizada.
-- A situação de cada link da página é lida em links_by_code.
--
-- Listar (20 por página, com a paginação do driver):
--   SELECT code, destination_url, created_at, expires_at
--   FROM links_by_user WHERE user_id = ?;
--
-- Gravar somente depois que o INSERT em links_by_code for aceito:
--   INSERT INTO links_by_user (user_id, created_at, code, destination_url, expires_at)
--   VALUES (?, ?, ?, ?, ?);
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS url_shortener.links_by_user (
    user_id         uuid,
    created_at      timestamp,
    code            text,
    destination_url text,
    expires_at      timestamp,
    PRIMARY KEY ((user_id), created_at, code)
) WITH CLUSTERING ORDER BY (created_at DESC, code ASC);

-- ---------------------------------------------------------------------------
-- users_by_email: fazer login
--
-- Único lugar com dados pessoais. Os links guardam só o user_id, então apagar
-- esta linha remove o e-mail e mantém os links funcionando.
--
-- email: sempre em minúsculas e sem espaços nas pontas.
-- role:  USER ou ADMIN.
--
-- Entrar:
--   SELECT user_id, password_hash, role FROM users_by_email WHERE email = ?;
--
-- Cadastrar (se o e-mail já existir, nada é gravado):
--   INSERT INTO users_by_email (email, user_id, password_hash, role, created_at)
--   VALUES (?, ?, ?, 'USER', ?) IF NOT EXISTS;
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS url_shortener.users_by_email (
    email         text,
    user_id       uuid,
    password_hash text,
    role          text,
    created_at    timestamp,
    PRIMARY KEY (email)
);
