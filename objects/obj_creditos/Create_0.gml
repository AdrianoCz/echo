// Configurações da tela (1366x768)
gui_w = 1366;
gui_h = 768;

// --- CONTROLE DE TEMPOS (em segundos) ---
var _fps = game_get_speed(gamespeed_fps);

tempo_espera_inicial = 3.8 * _fps; // Tela vazia antes de tocar a música e abrir o logo
tempo_logo           = 10 * _fps; // Quanto tempo o logo fica na tela
tempo_slide_pessoa   = 3.5 * _fps; // Quanto tempo cada participante fica na tela
tempo_pausa_vazia    = 0.8 * _fps; // Tela limpa/vazia entre um item e outro
tempo_slide_final    = 9999999999999999999999.0 * _fps; // Tempo do último slide ("Obrigado por jogar!")

// --- ÁUDIO ---
musica_creditos = snd_creditos; // Nome do seu asset de áudio
tocar_musica_ao_iniciar = true;

// --- LOGO DO JOGO ---
spr_logo = spt_logo; // Substitua pelo sprite do seu logo (se não existir, usa texto de fallback)
escala_logo = 2.0;
                audio_play_sound(musica_creditos, 10, true);
// --- LISTA DE SLIDES ---
// Tipos: "LOGO", "PESSOA", "FINAL"
slides = [
    {
        tipo: "LOGO",
        nome: "",
        cargo: ""
    },
 {
        tipo: "PESSOA",
        nome: "Team Echory",
        cargo: "Uma produção de:"
    },
    {
        tipo: "PESSOA",
        nome: "Adriano Cezar Gomes Rodrigues da Rocha",
        cargo: "Programação e Design de som"
    },
    {
        tipo: "PESSOA",
        nome: "Ana Carolina Santos Moreira da Silva",
        cargo: "Arte e Direção Artística"
    },
    {
        tipo: "PESSOA",
        nome: "Maria Clara Leandro Lima Rodrigues",
        cargo: "Roteiro e Direção de história"
    },
	 {
        tipo: "PESSOA",
        nome: "Victória Fabriscia Ferreira de Moraes",
        cargo: "Consultoria de arte"
    },
	{
        tipo: "PESSOA",
        nome: "Bruno Pinho de Moraes",
        cargo: "Consultoria geral"
    },
	{
        tipo: "PESSOA",
        nome: "Rafael Delforge Samy Fernandes",
        cargo: "Consultoria geral"
    },
		{
        tipo: "PESSOA",
        nome: "'Tá muito bonito o jogo'",
        cargo: "Review de Olavo Menezes"
    },
		{
        tipo: "PESSOA",
        nome: "Ligue 188",
        cargo: "Centro de Valorização da Vida"
    },
    {
        tipo: "FINAL",
        nome: "Obrigado por jogar!",
        cargo: ""
    }
];

// --- CONTROLE DE ESTADO ---
estado = "ESPERA_INICIAL"; // "ESPERA_INICIAL", "EXIBINDO", "PAUSA_VAZIA", "CONCLUIDO"
indice_slide = 0;
timer = tempo_espera_inicial;

// --- CORES ---
cor_fundo = c_black;
cor_nome  = c_white;
cor_cargo = c_dkgray;

function obter_duracao_slide(_tipo) {
    switch (_tipo) {
        case "LOGO":   return tempo_logo;
        case "PESSOA": return tempo_slide_pessoa;
        case "FINAL":  return tempo_slide_final;
        default:       return tempo_slide_pessoa;
    }
}