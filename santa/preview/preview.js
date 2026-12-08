const screen = document.querySelector("#screen");
const sceneName = document.querySelector("#scene");
const time = document.querySelector("#time");
const chapter = document.querySelector("#chapter");
const position = document.querySelector("#position");
const play = document.querySelector("#play");
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)").matches;
const banner = " SANTA/400".padEnd(59) + "NORTH POLE SYSTEMS";
const footer = " F3=Exit".padEnd(53) + "IBM AS/400  |  1988";
let frame = 0;
let timer;

FRAMES.forEach(([name], index) => {
  if (index === 0 || name !== FRAMES[index - 1][0]) {
    chapter.add(new Option(name, String(index)));
  }
});
position.max = FRAMES.length - 1;

function show(index) {
  frame = (index + FRAMES.length) % FRAMES.length;
  const [name, rows] = FRAMES[frame];
  screen.textContent = [banner, ...rows.map(row => " " + row), footer].join("\n");
  sceneName.textContent = name;
  time.textContent = `${String(frame + 1).padStart(2, "0")} / ${FRAMES.length}`;
  position.value = frame;
  chapter.selectedIndex = Array.from(chapter.options).findIndex(option => option.text === name);
}

function setPlaying(playing) {
  clearInterval(timer);
  timer = playing ? setInterval(() => show(frame + 1), 1000) : undefined;
  play.textContent = playing ? "Pause" : "Play";
}

function step(distance) {
  setPlaying(false);
  show(frame + distance);
}

play.onclick = () => setPlaying(timer === undefined);
document.querySelector("#previous").onclick = () => step(-1);
document.querySelector("#next").onclick = () => step(1);
chapter.onchange = () => show(Number(chapter.value));
position.oninput = () => {
  setPlaying(false);
  show(Number(position.value));
};

show(0);
setPlaying(!reducedMotion);
