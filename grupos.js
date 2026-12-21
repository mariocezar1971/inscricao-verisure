/* Verisure — lista suspensa de grupos no campo #grupo.
   Transforma o campo "Grupo" das ferramentas em uma lista suspensa com os
   grupos cadastrados em cadastro-grupos.html. Não é destrutivo: o campo
   continua aceitando texto livre, e funciona offline (guarda um cache local). */
(function(){
  var API="https://ssolrvckfnchrwpnvegb.supabase.co/functions/v1/trabalhos-verisure";
  var CFG_GRUPO="__verisure__", CFG_FERR="grupos", CACHE="verisure_grupos_cache";
  function fill(dl,names){
    if(!dl) return; var u=[];
    (names||[]).forEach(function(n){ n=String(n||"").trim(); if(n && u.indexOf(n)<0) u.push(n); });
    dl.innerHTML=u.map(function(n){ return '<option value="'+n.replace(/"/g,"&quot;")+'"></option>'; }).join("");
  }
  function run(){
    var inp=document.getElementById("grupo"); if(!inp) return;
    var dl=document.getElementById("vzGruposDL");
    if(!dl){ dl=document.createElement("datalist"); dl.id="vzGruposDL"; document.body.appendChild(dl); }
    inp.setAttribute("list","vzGruposDL"); inp.setAttribute("autocomplete","off");
    try{ fill(dl, JSON.parse(localStorage.getItem(CACHE)||"[]")); }catch(e){}
    fetch(API,{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({action:"get",grupo:CFG_GRUPO,ferramenta:CFG_FERR})})
      .then(function(r){ return r.json(); })
      .then(function(o){ var arr=(o&&o.dados&&o.dados.grupos)||[]; var names=arr.map(function(x){ return x&&x.nome; }).filter(Boolean);
        if(names.length){ fill(dl,names); try{ localStorage.setItem(CACHE,JSON.stringify(names)); }catch(e){} } })
      .catch(function(){});
  }
  if(document.readyState==="loading") document.addEventListener("DOMContentLoaded",run); else run();
})();
