// Início do funcionário e do gerente: um painel com os números do sistema inteiro.
// Os dados vêm de GET /api/painel (só a equipe consegue chamar).
import {api, campo, elemento, situacoes} from "./api.js";

// classe da etiqueta colorida de cada status (as cores estão no inicio.css)
const classeStatus = {PENDENTE: "pendente", EM_ROTA: "em-rota", CONCLUIDA: "concluida", CANCELADA: "cancelada"};

function escrever(id, valor) {
    campo(id).textContent = valor;
}

function mostrarNumeros(painel) {
    const s = painel.solicitacoes;
    escrever("qtd-pendente", s.PENDENTE);
    escrever("qtd-em-rota", s.EM_ROTA);
    escrever("qtd-concluida", s.CONCLUIDA);
    escrever("qtd-cancelada", s.CANCELADA);
    escrever("qtd-total", painel.totalSolicitacoes + " solicitações no total");
    const taxa = painel.totalSolicitacoes ? Math.round(s.CONCLUIDA * 100 / painel.totalSolicitacoes) : 0;
    escrever("taxa-conclusao", taxa + "% de todas as solicitações");

    escrever("qtd-residuos", painel.residuos);
    escrever("qtd-usuarios", painel.usuarios);
    escrever("qtd-equipe", painel.funcionarios + painel.gerentes);
    escrever("detalhe-equipe", painel.funcionarios + " funcionário(s) e " + painel.gerentes + " gerente(s)");
    escrever("qtd-pontos", painel.pontos);
}

function mostrarRecentes(recentes) {
    const lista = campo("recentes");
    for (const p of recentes) {
        const item = elemento("li");
        const texto = elemento("div");
        texto.append(elemento("p", p.solicitante + " · " + p.bairro, "item-titulo"),
            elemento("p", p.material + " · " + new Date(p.dataSolicitacao).toLocaleString("pt-BR"), "item-sub"));
        item.append(texto, elemento("span", situacoes[p.status], "etiqueta " + classeStatus[p.status]));
        lista.append(item);
    }
    if (!recentes.length) lista.append(elemento("li", "Nenhuma solicitação registrada ainda.", "item-sub"));
}

// barrinhas horizontais: a maior categoria ocupa a largura toda
function mostrarPorTipo(porTipo) {
    const lista = campo("por-tipo");
    const maior = Math.max(1, ...Object.values(porTipo));
    for (const [tipo, quantidade] of Object.entries(porTipo)) {
        const item = elemento("li");
        const topo = elemento("div", null, "barra-topo");
        topo.append(elemento("span", tipo), elemento("strong", quantidade));
        const trilho = elemento("div", null, "barra-trilho");
        const barra = elemento("div", null, "barra");
        barra.style.width = (quantidade * 100 / maior) + "%";
        trilho.append(barra);
        item.append(topo, trilho);
        lista.append(item);
    }
}

function mostrarUltimasAcoes(acoes) {
    campo("bloco-log").hidden = false;
    const lista = campo("ultimas-acoes");
    for (const r of acoes) {
        const item = elemento("li");
        const texto = elemento("div");
        texto.append(elemento("p", r.nomeUsuario + " · " + r.acaoLog.replaceAll("_", " ").toLowerCase(), "item-titulo"),
            elemento("p", r.alvo, "item-sub"));
        item.append(texto, elemento("span", new Date(r.dataRegistro).toLocaleString("pt-BR"), "item-sub"));
        lista.append(item);
    }
    if (!acoes.length) lista.append(elemento("li", "Nenhuma ação registrada ainda.", "item-sub"));
}

export async function iniciar(perfil) {
    campo("saudacao").textContent = "Olá, " + perfil.nome;
    campo("data-hoje").textContent = new Date().toLocaleDateString("pt-BR");

    const painel = await api("painel");
    mostrarNumeros(painel);
    mostrarRecentes(painel.recentes);
    mostrarPorTipo(painel.residuosPorTipo);
    if (perfil.cargo === "GERENTE") {
        campo("ver-todas").textContent = "Ver todas";
        campo("ver-todas").href = "todas-solicitacoes.html";
        mostrarUltimasAcoes(painel.ultimasAcoes);
    }
}
