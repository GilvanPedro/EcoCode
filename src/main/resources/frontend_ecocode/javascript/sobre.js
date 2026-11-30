// Página Sobre o Echoes: o conteúdo é fixo no HTML.
// Aqui só arrumamos o menu quando a pessoa abre a página sem estar logada.
export async function iniciar(perfil) {
    if (perfil) return;

    document.body.classList.add("sem-login");

    const menu = document.getElementById("menu");
    menu.innerHTML = `
        <a href="sobre.html" class="ativo">Sobre o Echoes</a>
        <a href="login.html">Entrar</a>
        <a href="cadastro.html">Criar conta</a>`;
}
