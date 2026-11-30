import {acao, api, aviso, campo, mostrarAvisoPendente, pagina, perfilSeLogado} from "./api.js";

// link simples do menu lateral (sem a classe btn-acao, que deixava o item com cara de botão branco)
function itemMenu(texto, href) {
    const a = document.createElement("a");
    a.textContent = texto;
    a.href = href;
    return a;
}

async function iniciar() {
    mostrarAvisoPendente(); // aviso deixado pela tela anterior (ex.: "Alterações salvas.")
    const publico = ["login", "cadastro"].includes(pagina);
    const aberta = pagina === "sobre"; // a página Sobre abre com ou sem login
    const perfil = publico ? null : aberta ? await perfilSeLogado() : await api("perfil");
    if (perfil) {
        campo("usuario-nome").textContent = perfil.nome;
        campo("usuario-info").textContent = perfil.cargo;
        const menu = document.querySelector("nav.menu");
        if (!menu.querySelector('[href="inicio.html"]')) menu.prepend(itemMenu("Início", "inicio.html"));
        if (perfil.cargo !== "USUARIO" && !menu.querySelector('[href="fila-coletas.html"]'))
            menu.append(itemMenu("Fila de coletas", "fila-coletas.html"));
        // "Sobre o Echoes" fica sempre como último item do menu
        menu.append(menu.querySelector('[href="sobre.html"]') || itemMenu("Sobre o Echoes", "sobre.html"));
        const gerencia = ["pontos-coleta", "alterar-cargo", "log-auditoria", "todas-solicitacoes"];
        for (const nome of gerencia) {
            if (perfil.cargo !== "GERENTE") menu.querySelector(`[href="${nome}.html"]`)?.remove();
        }
        if ((gerencia.includes(pagina) && perfil.cargo !== "GERENTE") ||
            (["todas-solicitacoes", "fila-coletas"].includes(pagina) && perfil.cargo === "USUARIO")) {
            location.replace("inicio.html");
            return;
        }
        for (const sair of document.querySelectorAll('a[href="login.html"]')) {
            acao(sair, "click", async () => { await api("logout", "POST"); location.replace("login.html"); });
        }
    }
    const modulo = pagina === "inicio" ? "painel" : pagina === "pontos-coleta" ? "ponto-coleta" : pagina;
    const tela = await import("./" + modulo + ".js");
    await tela.iniciar(perfil);
}
iniciar().catch(erro => aviso(erro.message));
