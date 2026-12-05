// ============================================================
//  scr_enfrentamento_dados  (SCRIPT)  -  O Enfrentamento das Barreiras
//
//  >>> TODO O CONTEÚDO DO MINIGAME FICA AQUI. <<<
//  Para mudar fragmentos, ligações, textos ou sanidade, edite só este arquivo.
//  Crie um Script chamado scr_enfrentamento_dados e cole este conteúdo.
//
//  COMO FUNCIONA
//  - Fragmentos = os nós do muro (memórias e diálogos). O jogador arrasta de um
//    nó até outro para ligá-los.
//  - Ligações = os pares que pertencem à mesma lembrança (as ligações CORRETAS).
//    Qualquer outro par é um erro. Fragmentos que não aparecem em nenhuma
//    ligação funcionam como "mentiras" da mente (iscas).
//  - Cada ligação correta desfaz uma camada da distorção visual.
//  - Quando todas as ligações são feitas, as "final_linhas" são exibidas.
//  - Se os erros chegarem a "max_erros", as "falha_linhas" são exibidas.
//
//  DICAS DE EDIÇÃO
//  - A tela é 1366 x 768. Mantenha os nós em x de 140 a 1226 e y de 170 a 620.
//    Cada nó ocupa 250 x 76 px (centrado em x, y): deixe ~40 px entre eles.
//  - Cada "id" de fragmento deve ser ÚNICO. As ligações usam esses ids.
//  - Se errar um id, o jogo avisa na janela Output: "[Enfrentamento] ...".
//  - Use aspas curvas “ ” dentro dos textos (evita problemas com as aspas "").
//  - Textos de nó: até ~60 caracteres (cabem em 3 linhas).
// ============================================================

function enfrentamento_dados() {
    return {

        // ---------- Textos gerais ----------
        titulo: "O MURO",
        instrucao: "Ligue os fragmentos que pertencem à mesma lembrança. Arraste de um nó até outro.",

        // ---------- FRAGMENTOS (nós do muro) ----------
        // id:    nome único (usado nas ligações)
        // texto: o que aparece no nó
        // tipo:  "memoria" (azul) ou "dialogo" (âmbar)  [opcional, padrão "memoria"]
        // x, y:  posição do centro do nó na tela
        fragmentos: [
            { id: "mae",          tipo: "dialogo", x: 220,  y: 230, texto: "Mãe de Íris: “Você não tem culpa.”" },
            { id: "chuva",        tipo: "memoria", x: 520,  y: 230, texto: "A chuva forte daquela tarde" },
            { id: "nunca_gostei", tipo: "dialogo", x: 820,  y: 230, texto: "“Eu nunca gostei dela de verdade.”" },
            { id: "ligacao",      tipo: "memoria", x: 1120, y: 230, texto: "A ligação que ninguém atendeu" },

            { id: "celular",      tipo: "memoria", x: 220,  y: 390, texto: "O celular vibrando sobre a mesa" },
            { id: "funeral",      tipo: "memoria", x: 520,  y: 390, texto: "O funeral, do lado de fora da porta" },
            { id: "convite",      tipo: "dialogo", x: 820,  y: 390, texto: "Íris: “Me espera no portão da biblioteca?”" },
            { id: "culpa_dela",   tipo: "dialogo", x: 1120, y: 390, texto: "“Íris foi embora porque quis.”" },

            { id: "nao_aconteceu", tipo: "dialogo", x: 220, y: 550, texto: "“Isso nunca aconteceu.”" },
            { id: "resposta",     tipo: "dialogo", x: 520,  y: 550, texto: "Amélie: “Já vou, só mais cinco minutos...”" },
            { id: "hospital",     tipo: "memoria", x: 820,  y: 550, texto: "O corredor frio do hospital" }
        ],

        // ---------- LIGAÇÕES CORRETAS ----------
        // a, b:       ids dos dois fragmentos que se ligam (a ordem não importa)
        // revelacao:  texto que aparece quando o jogador acerta
        // dica:       texto mostrado ao apertar H (opcional)
        // requer:     nº (1, 2, 3...) da ligação que precisa estar feita ANTES desta,
        //             contando pela posição nesta lista. 0 = sem requisito. (opcional)
        ligacoes: [
            { a: "chuva",    b: "convite",
              revelacao: "Choveu naquela tarde. Íris pediu que você a esperasse no portão da biblioteca.",
              dica: "Onde tudo começou: o clima e o convite.", requer: 0 },

            { a: "convite",  b: "resposta",
              revelacao: "Você prometeu ir, mas se atrasou. Foram só cinco minutos.",
              dica: "O que Amélie respondeu ao convite?", requer: 0 },

            { a: "resposta", b: "celular",
              revelacao: "Enquanto isso, o celular vibrava sobre a mesa e você não olhou.",
              dica: "O que estava acontecendo enquanto ela se atrasava?", requer: 0 },

            { a: "celular",  b: "ligacao",
              revelacao: "Era Íris ligando. Ninguém atendeu.",
              dica: "O que o celular estava avisando?", requer: 0 },

            { a: "ligacao",  b: "hospital",
              revelacao: "Quando você finalmente soube, já estava no corredor do hospital.",
              dica: "Para onde a ligação perdida levou?", requer: 4 },

            { a: "hospital", b: "mae",
              revelacao: "A mãe de Íris disse que a culpa não era sua. Você não conseguiu ouvir.",
              dica: "Quem tentou consolar Amélie no hospital?", requer: 5 },

            { a: "mae",      b: "funeral",
              revelacao: "No funeral, você ficou do lado de fora. Não conseguiu entrar.",
              dica: "O último adeus que Amélie não conseguiu dar.", requer: 6 }
        ],

        // ---------- FINAL (todas as ligações feitas) ----------
        // Cada item é uma tela de texto. O jogador avança com clique ou espaço.
        final_linhas: [
            "O corredor que não termina. A sala que se repete. Os dias todos iguais.",
            "Nada disso estava se quebrando. Era você, se protegendo.",
            "O universo só se desfez porque a sua mente não queria aceitar que Íris se foi.",
            "Dói. E vai doer. Mas você não está sozinha nisso.",
            "Amélie respira fundo. Devagar, o mundo volta ao lugar."
        ],

        // ---------- FALHA (erros chegaram ao máximo) ----------
        falha_linhas: [
            "As lembranças doem demais. Você recua.",
            "O muro se fecha de novo, mais alto. Por enquanto."
        ],

        // ---------- Mensagens do jogo ----------
        msg_erro: [
            "Esses fragmentos não pertencem à mesma lembrança.",
            "Isso não se encaixa. Talvez seja só uma mentira da sua mente.",
            "Não foi assim que aconteceu."
        ],
        msg_cedo:      "Esse elo é verdadeiro, mas ainda não é a hora de lembrar dele.",
        msg_repetido:  "Esse elo já foi refeito.",
        msg_sem_dicas: "Você já não consegue pensar em mais nenhuma pista.",

        // ---------- Regras e sanidade ----------
        config: {
            max_erros: 6,              // erros até recuar (falha)
            max_dicas: 3,              // quantas vezes H pode ser usado
            dica_destaca_nos: false,   // true = a dica também ilumina os dois nós por 3 s
            duracao_fim: 3,            // segundos de fade-out depois das linhas finais

            sanidade_falha: -10,       // aplicada se o jogador recuar

            // Sanidade ao concluir, pela pontuação de erros (erros + 0,5 por dica usada).
            // Vale a PRIMEIRA faixa em que a pontuação é <= ate_erros. Mantenha em ordem crescente.
            faixas_sanidade: [
                { ate_erros: 1,  valor: 12 },
                { ate_erros: 3,  valor: 6  },
                { ate_erros: 99, valor: 2  }
            ]
        }
    };
}
