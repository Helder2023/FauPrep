//JS simples (efeito futuro)
    document.querySelectorAll("button").forEach(btn=>{
      btn.addEventListener("click", ()=>{
        console.log("Botão clicado:", btn.innerText);
      });
    });

    