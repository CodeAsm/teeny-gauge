const history = { cpu: [], mem: [] };

function draw(canvas, data, color) {
  const c = canvas.getContext("2d");
  c.clearRect(0,0,canvas.width,canvas.height);
  c.strokeStyle = color;
  c.beginPath();
  data.forEach((v,i)=>{
    const x = i * (canvas.width / data.length);
    const y = canvas.height - v;
    if (i===0) c.moveTo(x,y);
    else c.lineTo(x,y);
  });
  c.stroke();
}

async function update() {
  const r = await fetch("/cgi-bin/stats.cgi");
  const s = await r.json();

  history.cpu.push(s.cpu);
  history.mem.push(s.mem);
  if (history.cpu.length > 50) {
    history.cpu.shift();
    history.mem.shift();
  }

  draw(cpu, history.cpu, "#4cc2ff");
  draw(mem, history.mem, "#4caf50");
}

setInterval(update, 1000);
update();