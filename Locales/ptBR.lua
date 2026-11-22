local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.ptBR = {
  -- Chat
  ["loaded"] = "carregado",
  ["game sounds: %s (%d missing on this client)"] = "sons do jogo: %s (%d não existem neste cliente)",
  ["usage: /icu test <%s>"] = "uso: /icu test <%s>",
  ['%s: no sound ("%s" does not play on this client)'] = '%s: sem som ("%s" não toca neste cliente)',
  ["file not found: Sounds/Custom/%s (restart the game after copying a new file)"] =
    "arquivo não encontrado: Sounds/Custom/%s (reinicie o jogo depois de copiar um arquivo novo)",
  ["this sound does not play on this client"] = "este som não toca neste cliente",
  ["fill in the file and the name"] = "preencha o arquivo e o nome",

  -- Enemy list
  ["Enemies (%d)"] = "Inimigos (%d)",
  ["+%d easier"] = "+%d mais fáceis",
  ["Sorted: most dangerous first"] = "Ordem: mais perigosos primeiro",
  ["Sorted: easiest first"] = "Ordem: mais fáceis primeiro",
  ["Lock position and size"] = "Travar posição e tamanho",
  ["Unlock to move and resize"] = "Destravar para mover e redimensionar",
  ["unlocked: drag to move"] = "destravada: arraste para mover",
  ["Hide until a new enemy shows up"] = "Esconder até aparecer um inimigo novo",
  ["Level %s"] = "Level %s",
  ["Not seen for a while"] = "Sumiu faz um tempo",
  ["Arrived during combat: cannot be clicked until combat ends"] =
    "Chegou durante o combate: só dá para clicar quando o combate acabar",
  ["Left click: target · Right click: blacklist"] = "Clique esquerdo: alvo · Clique direito: lista negra",

  -- Menus
  ["Add to blacklist"] = "Adicionar à lista negra",
  ["Remove from blacklist"] = "Remover da lista negra",
  ["Add guild <%s> to blacklist"] = "Adicionar a guilda <%s> à lista negra",
  ["Remove guild <%s> from blacklist"] = "Remover a guilda <%s> da lista negra",

  -- Killing blow texts (defaults)
  ["Killing Blow!"] = "Golpe Fatal!",
  ["Double Kill!"] = "Abate Duplo!",
  ["Triple Kill!"] = "Abate Triplo!",
  ["Quad Kill!"] = "Abate Quádruplo!",
  ["Penta Kill!"] = "Abate Quíntuplo!",
  ["Multi Kill! x{n}"] = "Multiabate! x{n}",

  -- Settings window
  ["Language"] = "Idioma",
  ["Reload"] = "Recarregar",
  ["Alerts"] = "Avisos",
  ["Blacklists"] = "Listas negras",
  ["My sounds"] = "Meus sons",
  ["Places"] = "Lugares",
  ["List & timers"] = "Lista e tempos",
  ["Killing blow"] = "Golpe fatal",
  ["None"] = "Nenhum",
  ["Play"] = "Tocar",
  ["Add"] = "Adicionar",
  ["seconds"] = "segundos",

  ["The sound that plays when an enemy shows up. Blacklists win over the level color."] =
    "O som que toca quando um inimigo aparece. A lista negra vale mais que a cor do level.",
  ["By level color"] = "Pela cor do level",
  ["Grey"] = "Cinza",
  ["Green"] = "Verde",
  ["Yellow"] = "Amarelo",
  ["Orange"] = "Laranja",
  ["Red / ??"] = "Vermelho / ??",
  ["Special"] = "Especiais",
  ["Blacklisted player"] = "Jogador da lista negra",
  ["Blacklisted guild"] = "Guilda da lista negra",
  ["Targeting you"] = "Te mirando",
  ["Went into stealth"] = "Entrou em furtividade",
  ["Volume"] = "Volume",
  ["Sound channel"] = "Canal de som",
  ["The volume slider (Options > Audio) that controls ICU. Master follows only the master volume, so ICU plays even with game effects turned down."] =
    "O controle de volume (Opções > Áudio) que manda no ICU. Master segue só o volume geral, então o ICU toca mesmo com os efeitos do jogo baixos.",

  ["Players and guilds you always want to hear about. You can also right click a row of the list, or an enemy's portrait."] =
    "Jogadores e guildas de quem você sempre quer saber. Também dá para usar o clique direito numa linha da lista ou no retrato de um inimigo.",
  ["Players"] = "Jogadores",
  ["Guilds"] = "Guildas",
  ["first name and surname"] = "nome e sobrenome",
  ["guild name"] = "nome da guilda",
  ["No player on the blacklist yet."] = "Nenhum jogador na lista negra ainda.",
  ["No guild on the blacklist yet."] = "Nenhuma guilda na lista negra ainda.",

  ["Use your own sound files in any alert."] = "Use seus próprios arquivos de som em qualquer aviso.",
  ["How to add a sound"] = "Como adicionar um som",
  ["Copy an .ogg or .mp3 file to Interface/AddOns/ICU/Sounds/Custom"] =
    "Copie um arquivo .ogg ou .mp3 para Interface/AddOns/ICU/Sounds/Custom",
  ["Restart the game (new files only load when the game starts)"] =
    "Reinicie o jogo (arquivo novo só entra quando o jogo abre)",
  ["Type the file name and a short name below, then Add"] =
    "Digite abaixo o nome do arquivo e um nome curto, e clique em Adicionar",
  ["Your sounds"] = "Seus sons",
  ["file name, e.g. bruh.ogg"] = "arquivo, ex.: bruh.ogg",
  ["short name"] = "nome curto",
  ["No sound yet."] = "Nenhum som ainda.",

  ["Where ICU warns you. Killing blow sounds play everywhere."] =
    "Onde o ICU te avisa. Os sons de golpe fatal tocam em qualquer lugar.",
  ["Open world"] = "Mundo aberto",
  ["Capital cities"] = "Capitais",
  ["Sanctuaries"] = "Santuários",
  ["Dungeons and raids"] = "Masmorras e raides",
  ["Battlegrounds"] = "Campos de batalha",
  ["Sound"] = "Som",
  ["List"] = "Lista",

  ["How the enemy list looks and how long people stay on it."] =
    "Como a lista de inimigos aparece e quanto tempo cada um fica nela.",
  ["Enemy list"] = "Lista de inimigos",
  ["Maximum rows"] = "Máximo de linhas",
  ["Size"] = "Tamanho",
  ["Show sample list"] = "Mostrar lista de exemplo",
  ["Drag the list by its title; the lock on it keeps it in place. Drag its corner to resize."] =
    "Arraste a lista pelo título; o cadeado nela trava no lugar. Arraste o canto para redimensionar.",
  ["Timers"] = "Tempos",
  ["Strike out after not seen for"] = "Riscar depois de sumir por",
  ["Strike out a stealthed enemy after"] = "Riscar inimigo furtivo depois de",
  ["Remove from the list after"] = "Tirar da lista depois de",
  ["Warn again about the same player after"] = "Avisar de novo do mesmo jogador depois de",
  ["Warn again about targeting after"] = "Avisar de novo de quem te mira depois de",

  ["A sound and a text for each kill. {n} in a text becomes the number of kills in the streak."] =
    "Um som e um texto para cada abate. {n} num texto vira o número de abates da sequência.",
  ["Mode"] = "Modo",
  ["How ICU picks the sound and the text"] = "Como o ICU escolhe o som e o texto",
  ["By streak"] = "Por sequência",
  ["Random"] = "Sorteio",
  ["Random pairs"] = "Pares do sorteio",
  ["+ Add pair"] = "+ Adicionar par",
  ["Each kill draws one pair that has a sound or a text, never the same pair twice in a row."] =
    "Cada abate sorteia um par que tenha som ou texto, nunca o mesmo par duas vezes seguidas.",
  ["Kill #%d"] = "Abate nº %d",
  ["6th and up"] = "6º em diante",
  ["Options"] = "Opções",
  ["Show the text on screen"] = "Mostrar o texto na tela",
  ["Same text for every kill"] = "Mesmo texto para todos os abates",
  ["The streak ends after no kill for"] = "A sequência termina sem abate por",

  -- Game sounds
  ["Map Ping"] = "Ping no mapa",
  ["Whisper"] = "Sussurro",
  ["Ready Check"] = "Verificação de prontidão",
  ["Raid Warning"] = "Aviso de raide",
  ["Boss Whisper"] = "Sussurro de chefe",
  ["Alarm Clock"] = "Despertador",
  ["Party Invite"] = "Convite de grupo",
  ["Friend Online"] = "Amigo online",
}
