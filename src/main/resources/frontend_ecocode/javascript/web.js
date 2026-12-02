import {acao, api, aviso, campo, mostrarAvisoPendente, pagina, perfilSeLogado} from "./api.js";

// ---------- Menu de cada cargo ----------
// Cada cargo tem o seu menu. Um item é [texto, página] e um título de seção é só um texto.
// Para mudar o que alguém vê, mexa só aqui.
const MENUS = {
    USUARIO: [
        ["Início", "inicio"],
        ["Cadastrar resíduo", "cadastrar-residuo"],
        ["Meus resíduos", "meus-residuos"],
        ["Ponto mais próximo", "pmp"],
        ["Solicitar descarte", "solicitar-descarte"],
        ["Minhas solicitações", "solicitacoes"],
        ["Meu perfil", "perfil"],
        ["Sobre o Echoes", "sobre"]
    ],
    FUNCIONARIO: [
        ["Início", "painel-geral"],
        "Equipe",
        ["Fila de coletas", "fila-coletas"],
        ["Sobre o Echoes", "sobre"]
    ],
    GERENTE: [
        ["Início", "painel-geral"],
        "Equipe",
        ["Fila de coletas", "fila-coletas"],
        ["Pontos de coleta", "pontos-coleta"],
        ["Log de auditoria", "log-auditoria"],
        "Gerente",
        ["Todas as solicitações", "todas-solicitacoes"],
        ["Alterar cargo", "alterar-cargo"],
        ["Sobre o Echoes", "sobre"]
    ]
};

// Páginas que o cargo pode abrir mesmo sem estarem no menu dele.
// (pedido.html é o detalhe de uma solicitação, aberto a partir de "Minhas solicitações")
const EXTRAS = {USUARIO: ["pedido"], FUNCIONARIO: [], GERENTE: []};

// Para onde cada cargo vai quando tenta abrir uma página que não é dele
function paginaInicial(cargo) {
    return cargo === "USUARIO" ? "inicio.html" : "painel-geral.html";
}

function podeAbrir(cargo, nome) {
    const doMenu = (MENUS[cargo] || []).filter(Array.isArray).map(([, pag]) => pag);
    return doMenu.includes(nome) || (EXTRAS[cargo] || []).includes(nome);
}

function montarMenu(menu, cargo) {
    menu.replaceChildren();
    for (const item of MENUS[cargo] || []) {
        if (typeof item === "string") {
            const titulo = document.createElement("p");
            titulo.className = "menu-titulo";
            titulo.textContent = item;
            menu.append(titulo);
            continue;
        }
        const [texto, nome] = item;
        const a = document.createElement("a");
        a.textContent = texto;
        a.href = nome + ".html";
        // pedido.html faz parte de "Minhas solicitações", então esse item fica marcado
        if (nome === pagina || (pagina === "pedido" && nome === "solicitacoes")) a.className = "ativo";
        menu.append(a);
    }
}

async function iniciar() {
    mostrarAvisoPendente(); // aviso deixado pela tela anterior (ex.: "Alterações salvas.")
    const publico = ["login", "cadastro"].includes(pagina);
    const aberta = pagina === "sobre"; // a página Sobre abre com ou sem login
    const perfil = publico ? null : aberta ? await perfilSeLogado() : await api("perfil");

    if (perfil) {
        // Abriu pela barra de endereço uma página que não é do cargo? Volta pro início dele.
        if (!podeAbrir(perfil.cargo, pagina)) {
            location.replace(paginaInicial(perfil.cargo));
            return;
        }

        campo("usuario-nome").textContent = perfil.nome;
        campo("usuario-info").textContent = perfil.cargo;
        const menu = document.querySelector("nav.menu");
        if (menu) montarMenu(menu, perfil.cargo);

        for (const sair of document.querySelectorAll('a[href="login.html"]')) {
            acao(sair, "click", async () => { await api("logout", "POST"); location.replace("login.html"); });
        }
    }

    const modulo = pagina === "inicio" ? "painel" : pagina === "pontos-coleta" ? "ponto-coleta" : pagina;
    const tela = await import("./" + modulo + ".js");
    await tela.iniciar(perfil);
}

iniciar()
    .catch(erro => aviso(erro.message))
    // o menu fica escondido até ser montado, pra não aparecer o menu errado por um instante
    .finally(() => document.querySelector("nav.menu")?.classList.add("menu-pronto"));
