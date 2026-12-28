# Encurtador de URL

Sistema em que usuários com conta transformam endereços longos em endereços curtos, que qualquer pessoa pode acessar.

## Linguagem

**Link**:
O registro completo que associa um **Código** a uma **URL de destino** e pertence a um **Usuário**.
_Evitar_: URL encurtada, registro, atalho

**Código**:
A sequência curta que identifica um **Link**, como `abc123`. Nunca é reutilizada.
_Evitar_: short URL, hash, slug, ID

**URL curta**:
O endereço público de um **Link**, formado pelo domínio do sistema seguido do **Código**.
_Evitar_: Código, link curto

**URL de destino**:
O endereço original para onde o **Link** leva. Não muda depois que o **Link** é criado.
_Evitar_: long URL, URL longa, URL original

**Usuário**:
Pessoa com conta, a única que pode criar um **Link**.
_Evitar_: cliente, conta

**Visitante**:
Quem acessa uma **URL curta**. Não precisa de conta.
_Evitar_: usuário

**Link desativado**:
**Link** que o próprio dono tirou do ar e pode reativar. Continua registrado, mas não leva à **URL de destino**.
_Evitar_: link deletado, link removido, link bloqueado

**Link bloqueado**:
**Link** que um **Administrador** tirou do ar. Só um **Administrador** pode liberá-lo.
_Evitar_: link banido, link desativado

**Link expirado**:
**Link** que passou da data de validade definida na criação. Continua registrado, mas não leva mais à **URL de destino**.
_Evitar_: link vencido, link deletado

**Administrador**:
**Usuário** que também pode tirar do ar o **Link** de qualquer outro **Usuário**.
_Evitar_: moderador, superusuário
