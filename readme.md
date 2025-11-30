# MTA:SA Async Lib ⚡

Esta é uma biblioteca de assincronismo (Async/Await) feita especialmente para MTA:SA, usando Coroutines. Ela foi pensada para quem quer performance, segurança e tranquilidade ao lidar com tarefas assíncronas, sem dor de cabeça com memory leaks ou travamentos.

O objetivo aqui é acabar de vez com o famoso "Callback Hell", deixar seu código mais limpo e fácil de entender, e garantir que até servidores grandes rodem de forma estável.

## 🚀 Por que usar?

-   **Sem Memory Leaks:** O sistema cuida de tudo pra você, limpando referências, timers e conexões de banco automaticamente se algo der errado ou a thread expirar.
-   **Sintaxe Simples:** Escreva código assíncrono como se fosse sequencial, sem gambiarras.
-   **Banco de Dados Seguro:** Se um jogador sair enquanto uma query pesada está rodando, o handle do banco é liberado certinho (`dbFree`), evitando desperdício de memória.

## 📦 Como instalar

1. Baixe o arquivo `async.lua` aqui do repositório.
2. Coloque ele na pasta do seu resource (por exemplo: `utils/async.lua`).
3. Adicione no seu `meta.xml` como script (server ou client, depende de onde vai usar):

```xml
<script src="utils/async.lua" type="shared" />
```

## 📚 Como usar

### Exemplo básico: Esperar/Sleep

Chega de vários `setTimer`! Veja como seu código pode ficar mais limpo e fácil de entender:

```lua
Async(function(ctx)
    outputChatBox("Iniciando...")

    ctx:wait(1000) -- Espera 1 segundo sem travar nada
    outputChatBox("1...")

    ctx:wait(1000)
    outputChatBox("2...")

    outputChatBox("Fim!")
end)
```

### Exemplo com banco de dados

Carregue dados do banco sem travar o servidor. O handle do `dbQuery` é cuidado automaticamente:

```lua
function loadPlayerInventory(player)
    local playerID = getElementData(player, "ID")
    if not playerID then
        return false
    end

    Async(function(ctx)
        -- A query roda e o script "pausa" aqui até o banco responder
        -- Enquanto isso, o servidor segue normal para os outros jogadores
        local result = ctx:query(dbConnection, "SELECT * FROM inventory WHERE owner_id = ?", playerID)

        -- Segurança: o player ainda está online depois da espera?
        if not isElement(player) then
            return false
        end

        -- Tem resultado?
        if #result <= 0 then
            return iprint("Inventário vazio.")
        end

        iprint("Inventário carregado com sucesso!")
    end)
end
```

### Funções pesadas (hash de senha)

Ideal para sistemas de login e registro:

```lua
Async(function(ctx)
    local password = "minha_senha_forte"

    -- Gera hash bcrypt (pesado) em outra thread
    local hash = ctx:hashPassword(password)

    -- Verifica o hash
    local match = ctx:verifyPassword(password, hash)
    if not match then
        return iprint("Senha inválida!")
    end

    print("Senha válida!")
end)
```

### Timeout (segurança)

Evite que processos fiquem presos na memória caso algo dê errado:

```lua
Async(function(ctx)
    ctx:timeout(5000) -- Se essa rotina demorar mais de 5s, ela é destruída.

    ctx:wait(10000) -- Isso nunca vai terminar, o timeout mata a thread antes.
end)
```

## 🛠️ Referência rápida da API

| Método                              | O que faz?                                                                           |
| :---------------------------------- | :----------------------------------------------------------------------------------- |
| `Async(function(ctx))`              | Cria e inicia uma nova thread assíncrona.                                            |
| `ctx:wait(ms)`                      | Pausa a execução por X milissegundos. Também pode usar `ctx:sleep(ms)`.              |
| `ctx:query(connection, query, ...)` | Executa `dbQuery`, espera e retorna (result, rows, lastId). Faz `dbFree` automático. |
| `ctx:hashPassword(pass)`            | Gera hash bcrypt de forma assíncrona.                                                |
| `ctx:verifyPassword(p, h)`          | Verifica hash bcrypt de forma assíncrona.                                            |
| `ctx:timeout(ms)`                   | Define um tempo limite de vida para a thread.                                        |
| `ctx:destroy()`                     | Força o encerramento da thread e limpa a memória na hora.                            |

## 👤 Créditos

-   **Github:** [imfelipedev](https://github.com/imfelipedev)
-   **MTA:** zFelpsada

## 📄 Licença

Este projeto está sob a licença MIT. Fique à vontade para usar, modificar e compartilhar!

![Lua](https://img.shields.io/badge/Lua-5.1%20%7C%20JIT-blue)
![MTA](https://img.shields.io/badge/MTA-San%20Andreas-green)
![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)
