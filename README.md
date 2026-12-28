# Encurtador de URL

Transforma endereços longos em endereços curtos, como `dominio/j73wbLU`. É um projeto de estudo de system design: nasce para uso real pequeno, com um caminho documentado até 100 milhões de URLs por dia.

> **Situação:** em planejamento. O modelo de dados e as decisões estão prontos; a API ainda não foi escrita.

## Arquitetura

```mermaid
flowchart LR
    V[Visitante] -->|"GET /código"| API[API Spring Boot]
    U[Usuário] --> F[Site em React]
    F --> API
    API -->|contador e cache| R[(Redis)]
    API -->|links e usuários| C[(Cassandra)]
```

**Criar um link:** a API pega um número no contador do Redis, embaralha, converte para base 62 (sempre 7 caracteres) e grava no Cassandra só se o código ainda não existir.

**Abrir um link:** a API procura o código no Redis. Se não achar, busca no Cassandra, guarda no Redis por até 1 hora e redireciona.

## Regras

| Tema | Regra |
|---|---|
| Acesso | Só usuários com conta criam links; qualquer pessoa abre |
| Cadastro | Fechado no início, com contas criadas pelo administrador |
| Destino e validade | Definidos na criação e não mudam; a validade é opcional |
| Exclusão | Um link nunca é apagado, e o código nunca é reutilizado |
| URL repetida | Gera sempre um link novo |
| Situação | `ACTIVE`, `DISABLED` (pelo dono) ou `BLOCKED` (pelo administrador) |
| Destinos aceitos | `http` e `https`, até 2.048 caracteres, exceto o próprio domínio |
| Limites | 20 links por hora por usuário e 5 tentativas de login a cada 15 minutos |

| Ao abrir um link | Resposta |
|---|---|
| Ativo e dentro da validade | `302` para a URL de destino |
| Código inexistente | `404` |
| Desativado, bloqueado ou expirado | `410` |

## Modelo de dados

No Cassandra, cada tabela responde a uma consulta. As linhas são tracejadas porque não há chave estrangeira: quem garante as relações é a API.

```mermaid
erDiagram
    users_by_email ||..o{ links_by_code : "é dono de"
    users_by_email ||..o{ links_by_user : "lista"
    links_by_code ||..|| links_by_user : "mesmo link"

    users_by_email {
        text email PK "partição"
        uuid user_id
        text password_hash
        text role
        timestamp created_at
    }
    links_by_code {
        text code PK "partição"
        text destination_url
        uuid user_id
        text status
        timestamp created_at
        timestamp expires_at
    }
    links_by_user {
        uuid user_id PK "partição"
        timestamp created_at PK "ordenação"
        text code PK "ordenação"
        text destination_url
        timestamp expires_at
    }
```

| Tabela | Consulta que atende |
|---|---|
| `links_by_code` | Abrir um link a partir do código |
| `links_by_user` | Listar os links de um usuário, do mais novo ao mais antigo |
| `users_by_email` | Fazer login |

A situação do link fica só em `links_by_code`, para as duas tabelas de links nunca discordarem. O script completo está em [`database/schema.cql`](database/schema.cql).

## Escopo

- **Primeira versão:** login com e-mail e senha (JWT), criação, listagem, desativação e bloqueio de links, e o site em React depois da API.
- **Antes de abrir o cadastro:** recuperação de senha, confirmação de e-mail, checagem de sites maliciosos e exclusão de conta.
- **Fora da primeira versão:** métricas de cliques, código personalizado e login com Google.

## Criar o banco localmente

É preciso ter o Docker. Execute na raiz do projeto:

```bash
docker run -d --name encurtador-cassandra -p 9042:9042 cassandra:5.0
docker cp database/schema.cql encurtador-cassandra:/schema.cql
docker exec encurtador-cassandra cqlsh -f /schema.cql
docker exec encurtador-cassandra cqlsh -e "DESCRIBE TABLES"
```

O Cassandra pode levar um ou dois minutos para aceitar conexões. Se o terceiro comando falhar com `Unable to connect`, espere e tente de novo.

## Documentação

- [Glossário](GLOSSARY.md): os termos do projeto
- [Modelo de dados](database/schema.cql): as tabelas e a consulta que cada uma atende
- Decisões de arquitetura:
  - [Cassandra como banco de dados](docs/adr/0001-cassandra-como-banco.md)
  - [Código gerado por contador, com ofuscação](docs/adr/0002-codigo-por-contador-com-ofuscacao.md)
  - [Redirecionamento com 302](docs/adr/0003-redirecionamento-302.md)
