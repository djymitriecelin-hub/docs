center{text-align:center}/* assets/styles.css - Basic modern responsive styles */
:root{
  --accent:#00b4d8;
  --muted:#6b7280;
  --card:#ffffff;
  --bg:#f6f7fb;
  --radius:10px;
  --maxw:1100px;
  --shadow: 0 8px 20px rgba(15,23,42,0.08);
  --gap:18px;
  --accent-2:#0b6f6f;
}

*{box-sizing:border-box}
html,body{height:100%}
body{
  margin:0;
  font-family:Inter,system-ui,Roboto,Arial,sans-serif;
  background:var(--bg);
  color:#0b1220;
  -webkit-font-smoothing:antialiased;
  -moz-osx-font-smoothing:grayscale;
}

.container{max-width:var(--maxw);margin:0 auto;padding:18px}

/* Header */
.header{
  background:linear-gradient(90deg,var(--accent),#0077b6);
  color:white;padding:14px 0;
  box-shadow:0 4px 12px rgba(0,0,0,0.06);
}
.header .top{display:flex;align-items:center;justify-content:space-between;gap:12px}
.logo{display:flex;align-items:center;gap:10px;font-weight:700}
.logo .mark{width:44px;height:44px;border-radius:8px;background:#fff3;display:inline-flex;align-items:center;justify-content:center;font-weight:800;color:white}
.nav{display:flex;gap:14px;align-items:center}
.nav a{color:rgba(255,255,255,0.95);text-decoration:none;padding:6px 8px;border-radius:8px;font-weight:600}
.nav a:hover{background:rgba(255,255,255,0.06)}

/* Hero */
.hero{display:flex;gap:20px;align-items:center;padding:40px 0}
.hero .left{flex:1}
.hero h1{margin:0;font-size:28px;line-height:1.05}
.hero p{color:var(--muted);margin-top:8px}
.hero .cta{margin-top:14px;display:flex;gap:10px}
.btn{display:inline-block;padding:10px 16px;border-radius:9px;text-decoration:none;font-weight:700}
.btn-primary{background:var(--accent-2);color:white}
.btn-ghost{background:transparent;color:#0b1220;border:1px solid rgba(11,17,32,0.06)}

/* Grid of match cards */
.grid{display:grid;gap:var(--gap);grid-template-columns:repeat(auto-fill,minmax(320px,1fr))}
.card{background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow);overflow:hidden}
.card .meta{padding:12px;border-bottom:1px solid #f1f3f5}
.card .player{position:relative;padding-top:56.25%;background:#000}
.card iframe{position:absolute;inset:0;border:0;width:100%;height:100%}
.badge{display:inline-block;background:var(--accent-2);color:white;padding:6px 8px;border-radius:8px;font-size:13px;font-weight:700}

/* Schedule table */
.table{width:100%;border-collapse:collapse;background:white;border-radius:10px;overflow:hidden;box-shadow:var(--shadow)}
.table th,.table td{padding:12px 14px;text-align:left;border-bottom:1px solid #f1f3f5}
.table th{background:#fbfdff;font-weight:700;color:#0b1220}

/* Footer */
.footer{margin-top:40px;padding:28px 18px;background:#0b1220;color:#fff;border-top-left-radius:18px;border-top-right-radius:18px}
.footer .cols{display:flex;gap:24px;flex-wrap:wrap}
.footer a{color:rgba(255,255,255,0.85);text-decoration:none}

/* Responsive */
@media (max-width:880px){
  .hero{flex-direction:column;align-items:flex-start}
  .nav{display:none}
}
.small{font-size:13px;color:var(--muted)}
./* assets/script.js
   - Contains demo data and page rendering logic.
   - Edit `MATCHES` array to add your real streams.
*/

const MATCHES = [
  {
    id: "1",
    title: "Team A vs Team B",
    sport: "Soccer",
    datetime: "2025-11-29T20:00:00-05:00",
    source: "youtube",
    youtubeId: "VIDEO_ID_1",
    thumbnail: "https://i.ytimg.com/vi/VIDEO_ID_1/maxresdefault.jpg",
    league: "Local League",
    details: "Stadium: National Arena — Kickoff 8:00 PM"
  },
  {
    id: "2",
    title: "Club C vs Club D",
    sport: "Basketball",
    datetime: "2025-11-29T20:30:00-05:00",
    source: "twitch",
    twitchChannel: "CHANNEL_NAME",
    thumbnail: "https://static-cdn.jtvnw.net/jtv_user_pictures/placeholder-385x240.png",
    league: "Regional Cup",
    details: "Live from Club C channel"
  },
  {
    id: "3",
    title: "Regional Match M",
    sport: "Soccer",
    datetime: "2025-11-30T19:00:00-05:00",
    source: "facebook",
    fbUrl: "https://www.facebook.com/facebook/videos/FACEBOOK_VIDEO_ID",
    thumbnail: "https://via.placeholder.com/640x360.png?text=FB+Live",
    league: "Community League",
    details: "Hosted by Club M"
  }
];

/* Helper: format date/time to readable */
function formatDateTime(iso) {
  const d = new Date(iso);
  return d.toLocaleString(undefined, {dateStyle:'medium', timeStyle:'short'});
}

/* Render homepage grid of matches */
function renderHome() {
  const container = document.getElementById('matchesGrid');
  if(!container) return;
  container.innerHTML = MATCHES.map(m => `
    <article class="card">
      <div class="meta">
        <strong>${m.title}</strong>
        <div style="margin-top:8px">
          <span class="badge">${m.source.toUpperCase()}</span>
          <small style="margin-left:10px" class="small">${m.league} • ${formatDateTime(m.datetime)}</small>
        </div>
      </div>
      <div class="player">
        ${renderEmbedPreview(m)}
      </div>
      <div style="padding:12px">
        <a class="btn btn-primary" href="live.html?id=${m.id}">Watch Live</a>
        <span style="margin-left:10px" class="small">${m.details}</span>
      </div>
    </article>
  `).join('');
}

/* Render small embed preview (uses same embed) */
function renderEmbedPreview(m) {
  if(m.source === 'youtube') {
    return `<iframe src="https://www.youtube.com/embed/${m.youtubeId}?rel=0" title="${m.title}" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen></iframe>`;
  } else if(m.source === 'twitch') {
    // parent should be updated on deploy
    return `<iframe src="https://player.twitch.tv/?channel=${m.twitchChannel}&parent=localhost" allowfullscreen="true" scrolling="no"></iframe>`;
  } else if(m.source === 'facebook') {
    return `<iframe src="https://www.facebook.com/plugins/video.php?href=${encodeURIComponent(m.fbUrl)}" allowfullscreen></iframe>`;
  } else {
    return `<div style="background:#111;height:100%;display:flex;align-items:center;justify-content:center;color:#fff">No preview</div>`;
  }
}

/* Live page renderer (uses ?id=) */
function renderLive() {
  const params = new URLSearchParams(location.search);
  const id = params.get('id');
  const slot = document.getElementById('liveSlot');
  const meta = document.getElementById('liveMeta');
  if(!slot || !meta) return;

  const match = MATCHES.find(m => m.id === id) || MATCHES[0];
  slot.innerHTML = renderEmbedPreview(match);
  meta.innerHTML = `<h2 style="margin:6px 0">${match.title}</h2>
    <div class="small">${match.league} • ${formatDateTime(match.datetime)}</div>
    <p style="margin-top:10px">${match.details}</p>`;

  // Chat embed for YouTube/Twitch could be added here if desired.
}

/* Schedule page renderer */
function renderSchedule() {
  const tbody = document.getElementById('scheduleBody');
  if(!tbody) return;
  tbody.innerHTML = MATCHES.map(m => `
    <tr>
      <td>${new Date(m.datetime).toLocaleDateString()}</td>
      <td>${new Date(m.datetime).toLocaleTimeString([], {hour:'2-digit',minute:'2-digit'})}</td>
      <td><strong>${m.title}</strong><div class="small">${m.league}</div></td>
      <td class="small">${m.sport}</td>
      <td><a class="btn btn-primary" href="live.html?id=${m.id}">Watch</a></td>
    </tr>
  `).join('');
}

/* Highlights renderer */
function renderHighlights() {
  const container = document.getElementById('highlightsGrid');
  if(!container) return;
  // For this demo, reuse YouTube matches as highlights if youtubeId present
  const clips = MATCHES.filter(m => m.source === 'youtube');
  container.innerHTML = clips.map(c => `
    <article class="card">
      <div class="player">${renderEmbedPreview(c)}</div>
      <div style="padding:12px"><strong>${c.title} — Highlights</strong></div>
    </article>
  `).join('');
}

/* footer year */
function setYear() {
  const y = document.getElementById('year');
  if(y) y.textContent = new Date().getFullYear();
}

/* Run appropriate renderer depending on which element exists */
document.addEventListener('DOMContentLoaded', ()=>{
  setYear();
  renderHome();
  renderLive();
  renderSchedule();
  renderHighlights();
});<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Live Sports Hub – Watch Official Sports Streams</title>
  <meta name="description" content="Watch live sports from official YouTube, Facebook, and Twitch streams." />
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo">
        <div class="mark">LS</div>
        <div>
          <div style="font-weight:800">Live Sports Hub</div>
          <div class="small">Official streams only</div>
        </div>
      </div>

      <nav class="nav" aria-label="Main">
        <a href="index.html">Home</a>
        <a href="schedule.html">Schedule</a>
        <a href="highlights.html">Highlights</a>
        <a href="terms.html">Terms</a>
        <a href="contact.html">Contact</a>
      </nav>
    </div>
  </header>

  <main class="container">
    <section class="hero">
      <div class="left">
        <h1>Watch Live Sports — Official Streams</h1>
        <p>Soccer • Basketball • Local Leagues • Tournaments — All streams embedded from official YouTube, Facebook & Twitch sources.</p>
        <div class="cta">
          <a class="btn btn-primary" href="#liveNow">Watch Live Now</a>
          <a class="btn btn-ghost" href="schedule.html">View Today's Schedule</a>
        </div>
      </div>
      <div class="right" style="flex:0 0 360px">
        <div class="card" style="padding:12px">
          <strong>Coming Up</strong>
          <div style="margin-top:8px" class="small">Check the schedule for full listings and times.</div>
        </div>
      </div>
    </section>

    <section id="liveNow" style="margin-top:10px">
      <h3 style="margin-bottom:10px">Live Matches Happening Now</h3>
      <div class="grid" id="matchesGrid">
        <!-- JS fills this -->
      </div>
    </section>

    <section style="margin-top:28px">
      <h3>Latest Highlights</h3>
      <div class="grid" id="homeHighlights">
        <!-- Could render a few highlights (we reuse highlights page) -->
        <article class="card"><div style="padding:12px"><strong>Highlights are on the Highlights page</strong></div></article>
      </div>
    </section>

  </main>

  <footer class="footer">
    <div class="container">
      <div class="cols">
        <div style="flex:1">
          <div style="font-weight:800">Live Sports Hub</div>
          <div class="small">We embed official streams only. If you are the content owner and wish to remove a video, see our DMCA page.</div>
        </div>
        <div style="min-width:160px">
          <div style="font-weight:700">Site</div>
          <div class="small"><a href="index.html">Home</a><br><a href="schedule.html">Schedule</a><br><a href="highlights.html">Highlights</a></div>
        </div>
        <div style="min-width:200px">
          <div style="font-weight:700">Legal</div>
          <div class="small"><a href="terms.html">Terms</a><br><a href="dmca.html">DMCA</a></div>
        </div>
      </div>

      <div style="margin-top:18px" class="center small">© <span id="year"></span> Live Sports Hub — All content belongs to original owners.</div>
    </div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html><!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Live Match – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <div style="display:flex;gap:18px;flex-wrap:wrap">
      <div style="flex:1;min-width:320px">
        <div class="card">
          <div id="liveSlot" class="player" style="padding-top:56.25%"></div>
        </div>
      </div>

      <aside style="width:320px;min-width:260px">
        <div class="card" style="padding:12px" id="liveMeta">
          <!-- Meta filled by JS -->
        </div>

        <div class="card" style="padding:12px;margin-top:12px">
          <strong>Up Next</strong>
          <div style="margin-top:8px" id="upNext">
            <!-- Could list next matches -->
            <div class="small">See the Schedule page for full list.</div>
          </div>
        </div>
      </aside>
    </div>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html><!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Schedule – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <h2>Full Match Schedule</h2>
    <p class="small">Filter by sport/league using your browser find (or implement filters later).</p>

    <div style="margin-top:12px;overflow:auto">
      <table class="table" aria-describedby="schedule">
        <thead>
          <tr>
            <th>Date</th>
            <th>Time</th>
            <th>Match</th>
            <th>Sport</th>
            <th>Watch</th>
          </tr>
        </thead>
        <tbody id="scheduleBody">
          <!-- JS fills -->
        </tbody>
      </table>
    </div>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html> <!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Highlights – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <h2>Official Highlights</h2>
    <p class="small">All highlights are embedded from official channels.</p>

    <div class="grid" id="highlightsGrid">
      <!-- JS fills -->
    </div>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html> <!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Terms of Use – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <h2>Terms of Use</h2>
    <p>Last updated: Nov 25, 2025</p>

    <p><strong>1. Our Service</strong><br>
    Live Sports Hub is a link-and-embed aggregator. We do not host or upload any copyrighted sports video. All streams embedded on this site are provided by third-party services (YouTube, Twitch, Facebook) and belong to their respective owners.</p>

    <p><strong>2. Use Restrictions</strong><br>
    You agree not to copy or redistribute streams you do not own. The site is for informational and entertainment purposes only.</p>

    <p><strong>3. Changes</strong><br>
    We may change these terms at any time. Continued use constitutes acceptance.</p>

    <p class="small">If you need a custom Terms of Use for legal compliance, consider consulting an attorney.</p>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html> <!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>DMCA – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <h2>Copyright / DMCA Policy</h2>
    <p>If you are a rights owner and you believe content hosted on this site infringes your copyright, please send a DMCA takedown notice to:</p>

    <p><strong>Email:</strong> dmca@yourdomain.com</p>

    <p><strong>Include in your notice:</strong></p>
    <ol>
      <li>Your name and contact information.</li>
      <li>URL(s) of the material claimed to be infringing.</li>
      <li>A statement that you believe in good faith the use is not authorized.</li>
      <li>A statement, under penalty of perjury, that the information is accurate and you are the rights owner.</li>
      <li>Your signature (electronic acceptable).</li>
    </ol>

    <p>We will respond promptly and remove disputed content when appropriate.</p>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html> <!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Contact – Live Sports Hub</title>
  <link rel="stylesheet" href="assets/styles.css">
</head>
<body>
  <header class="header">
    <div class="container top">
      <div class="logo"><div class="mark">LS</div><div style="font-weight:800">Live Sports Hub</div></div>
      <nav class="nav"><a href="index.html">Home</a><a href="schedule.html">Schedule</a><a href="highlights.html">Highlights</a></nav>
    </div>
  </header>

  <main class="container">
    <h2>Contact</h2>
    <p>For partnership, DMCA, or general inquiries, email us at <strong>contact@yourdomain.com</strong>.</p>

    <div class="card" style="padding:14px;max-width:600px">
      <form action="#" method="post" onsubmit="alert('This is demo form — connect to your backend to handle messages.'); return false;">
        <label class="small">Name</label><br>
        <input name="name" type="text" style="width:100%;padding:10px;margin-top:6px;margin-bottom:10px" required>
        <label class="small">Email</label><br>
        <input name="email" type="email" style="width:100%;padding:10px;margin-top:6px;margin-bottom:10px" required>
        <label class="small">Message</label><br>
        <textarea name="message" style="width:100%;padding:10px;margin-top:6px;margin-bottom:10px" rows="6" required></textarea>
        <div style="margin-top:8px">
          <button class="btn btn-primary" type="submit">Send Message</button>
        </div>
      </form>
    </div>
  </main>

  <footer class="footer">
    <div class="container center small">© <span id="year"></span> Live Sports Hub</div>
  </footer>

  <script src="assets/script.js"></script>
</body>
</html>
