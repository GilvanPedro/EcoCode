export const campo = id => document.getElementById(id);
export const valor = id => campo(id).value;
export const pagina = location.pathname.split("/").pop().replace(".html", "");
export const situacoes = {
    DISPONIVEL: "Disponível", EM_SOLICITACAO: "Em solicitação", DESCARTADO: "Descartado",
    PENDENTE: "Pendente", EM_ROTA: "Em rota", CONCLUIDA: "Concluída", CANCELADA: "Cancelada"
};

export function elemento(tag, texto, classe) {
    const el = document.createElement(tag);
    if (texto != null) el.textContent = texto;
    if (classe) el.className = classe;
    return el;
}

export async function api(caminho, metodo = "GET", dados) {
    const resposta = await fetch("/api/" + caminho, {
        method: metodo, cache: "no-store",
        headers: {"Content-Type": "application/json", "X-EcoCode": "web"},
        body: dados === undefined ? undefined : JSON.stringify(dados)
    });
    if (resposta.status === 401 && caminho !== "login") location.replace("login.html");
    const texto = await resposta.text();
    const resultado = texto ? JSON.parse(texto) : null;
    if (!resposta.ok) throw new Error(resultado?.mensagem || (resposta.status === 401
        ? "E-mail ou senha inválidos." : "Não foi possível concluir a operação."));
    return resultado;
}

// Igual ao api("perfil"), mas não manda pro login se a pessoa não entrou.
// Usado na página Sobre, que qualquer um pode abrir.
export async function perfilSeLogado() {
    const resposta = await fetch("/api/perfil", {cache: "no-store", headers: {"X-EcoCode": "web"}});
    return resposta.ok ? resposta.json() : null;
}

// ---------- Alertas ----------
// aviso("texto")              -> alerta vermelho (erro), é o padrão
// aviso("texto", "sucesso")   -> alerta verde
// aviso("texto", "info")      -> alerta neutro
// O alerta aparece no canto da tela e some sozinho depois de alguns segundos.
const titulos = {erro: "Algo deu errado", sucesso: "Pronto!", info: "Aviso"};

export function aviso(mensagem, tipo = "erro") {
    // se tiver uma janela aberta (ex.: confirmação de exclusão), fecha pra pessoa ver o aviso
    if (tipo === "erro") document.querySelectorAll("dialog[open]").forEach(d => d.close());

    let pilha = campo("alertas");
    if (!pilha) {
        pilha = elemento("div", null, "toasts");
        pilha.id = "alertas";
        pilha.setAttribute("aria-live", "polite");
        document.body.append(pilha);
    }

    const alerta = elemento("div", null, "toast toast-" + tipo);
    alerta.setAttribute("role", tipo === "erro" ? "alert" : "status");

    const texto = elemento("div", null, "toast-texto");
    texto.append(elemento("strong", titulos[tipo] || titulos.info), elemento("p", mensagem));

    const fechar = elemento("button", "×", "toast-fechar");
    fechar.type = "button";
    fechar.setAttribute("aria-label", "Fechar aviso");

    alerta.append(texto, fechar);
    pilha.append(alerta);

    const sumir = () => {
        alerta.classList.add("saindo");
        setTimeout(() => alerta.remove(), 250);
    };
    fechar.addEventListener("click", sumir);
    setTimeout(sumir, tipo === "erro" ? 7000 : 4500);
}

// Para quando a tela recarrega ou troca de página logo depois da ação:
// guarda o aviso e ele aparece assim que a próxima tela abrir.
export function avisoDepois(mensagem, tipo = "sucesso") {
    try {
        sessionStorage.setItem("aviso_pendente", JSON.stringify({mensagem, tipo}));
    } catch (e) {
        // sem armazenamento, o aviso só não aparece
    }
}

export function mostrarAvisoPendente() {
    try {
        const guardado = sessionStorage.getItem("aviso_pendente");
        if (!guardado) return;
        sessionStorage.removeItem("aviso_pendente");
        const {mensagem, tipo} = JSON.parse(guardado);
        aviso(mensagem, tipo);
    } catch (e) {
        // ignora aviso guardado com defeito
    }
}

// Janela de confirmação no lugar do confirm() do navegador.
// Uso: if (!await confirmar("Cancelar esta coleta?")) return;
export function confirmar(mensagem, textoSim = "Confirmar", textoNao = "Voltar") {
    return new Promise(resolver => {
        const janela = elemento("dialog", null, "confirmacao");
        const titulo = elemento("h2", "Tem certeza?");
        const texto = elemento("p", mensagem);
        const acoes = elemento("div", null, "confirmacao-acoes");
        const nao = elemento("button", textoNao, "btn btn-secundario");
        const sim = elemento("button", textoSim, "btn btn-perigo");
        nao.type = sim.type = "button";
        acoes.append(nao, sim);
        janela.append(titulo, texto, acoes);
        document.body.append(janela);

        const responder = resposta => {
            janela.close();
            janela.remove();
            resolver(resposta);
        };
        nao.addEventListener("click", () => responder(false));
        sim.addEventListener("click", () => responder(true));
        janela.addEventListener("cancel", e => { e.preventDefault(); responder(false); }); // tecla Esc

        janela.showModal();
        nao.focus();
    });
}

export function acao(el, evento, executar) {
    el.addEventListener(evento, async e => {
        e.preventDefault();
        if (el.dataset.ocupado) return;
        el.dataset.ocupado = "sim";
        try { await executar(e); }
        catch (erro) { aviso(erro.message); }
        finally { delete el.dataset.ocupado; }
    });
}

export async function preencherBairros(select, atual = "") {
    select.replaceChildren(new Option("Selecione seu bairro", ""));
    for (const [id, nome] of Object.entries(await api("bairros"))) select.add(new Option(nome, id));
    select.value = atual;
}

export function link(texto, href) {
    const a = elemento("a", texto, "btn-acao");
    a.href = href;
    return a;
}

export function botao(texto, executar) {
    const b = elemento("button", texto, "btn btn-secundario");
    b.type = "button";
    acao(b, "click", executar);
    return b;
}

export function linha(tbody, valores) {
    const tr = tbody.insertRow();
    for (const valor of valores) {
        const td = tr.insertCell();
        if (valor instanceof Node) td.append(valor);
        else td.textContent = valor ?? "";
    }
    return tr;
}
