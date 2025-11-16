<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>DejaView — Result</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Major+Mono+Display&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet/dist/leaflet.js"></script>
    <style>
        :root {
            --bg: #0b0b0f;         /* near-black */
            --card: #121214;      /* dark card */
            --muted: #b3b3b3;     /* soft gray */
            --text: #f5f5f5;      /* light text */
            --accent: #f59e0b;    /* orange */
            --accent-2: #facc15;  /* gold */
            --success: #10b981;   /* green (unused here) */
            --border: #262626;    /* subtle border */
        }
        * { box-sizing: border-box; }
        body {
            background:
              radial-gradient(800px 600px at 12% 10%, rgba(245,158,11,0.14), transparent 60%),
              radial-gradient(900px 600px at 88% 15%, rgba(250,204,21,0.12), transparent 62%),
              linear-gradient(180deg, #0d0d11, #0b0b0f);
            color: var(--text);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }
        .container { width: 100%; max-width: 960px; }
        .site-brand { display: flex; justify-content: center; margin-bottom: 14px; }
        .brand-title {
            font-family: 'Major Mono Display', monospace;
            font-size: 30px; line-height: 1;
            background: linear-gradient(90deg, var(--accent), var(--accent-2));
            -webkit-background-clip: text; background-clip: text; color: transparent;
            margin: 0;
        }
        .card {
            background: linear-gradient(180deg, rgba(255,255,255,0.04), rgba(255,255,255,0.02));
            border: 1px solid var(--border);
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.35);
            backdrop-filter: blur(6px);
            overflow: hidden;
        }
        .header { padding: 28px 28px 0; }
        .title { margin: 0; font-size: 28px; letter-spacing: .2px; }
        .subtitle { margin: 8px 0 0; color: var(--muted); font-size: 14px; }
        .content { padding: 20px 28px 28px; }
        .file-row { display: flex; align-items: center; gap: 10px; color: var(--muted); }
        .file-pill {
            background: rgba(255,255,255,0.06);
            border: 1px solid var(--border);
            padding: 6px 10px; border-radius: 999px; font-size: 13px;
        }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-top: 16px; }
        .stat { background: rgba(255,255,255,0.04); border: 1px solid var(--border); padding: 14px; border-radius: 12px; }
        .label { color: var(--muted); font-size: 12px; text-transform: uppercase; letter-spacing: .6px; }
        .value { font-size: 20px; font-weight: 700; margin-top: 6px; }

        .views { margin-top: 18px; display: grid; grid-template-columns: 1fr; gap: 16px; }
        .view-card { display: flex; flex-direction: column; }
        .section-title { font-size: 12px; color: var(--muted); text-transform: uppercase; letter-spacing: .6px; margin-bottom: 8px; }
        .views #map, .views #pano { margin-top: 0; }
        #map { height: 420px; width: 100%; margin-top: 18px; border-radius: 14px; border: 1px solid var(--border); overflow: hidden; }
        #pano { width: 100%; height: 400px; margin-top: 18px; border-radius: 14px; border: 1px solid var(--border); overflow: hidden; filter: invert(1); }
        #toast { display:none; position: fixed; bottom: 20px; left: 50%; transform: translateX(-50%); z-index: 9999; }

        .actions { display: flex; gap: 12px; flex-wrap: wrap; margin-top: 18px; }
        .btn {
            appearance: none; border: none; cursor: pointer;
            padding: 10px 16px; border-radius: 10px; font-weight: 700;
            transition: transform .1s ease, box-shadow .2s;
            text-decoration: none;
        }
        .btn:active { transform: translateY(1px); }
        .btn-primary { background-image: linear-gradient(90deg, var(--accent), var(--accent-2)); color: #0b0b0f; box-shadow: 0 6px 16px rgba(245,158,11,0.35); }
        .btn-primary:hover { filter: brightness(1.05); box-shadow: 0 8px 22px rgba(250,204,21,0.28); }
        .btn-ghost { background: rgba(255,255,255,0.06); color: var(--text); border: 1px solid var(--border); }
        .btn-ghost:hover { border-color: var(--accent); box-shadow: 0 0 0 2px rgba(245,158,11,0.18) inset; }

        .notice { background: rgba(245,158,11,0.08); border: 1px dashed #a16207; color: var(--muted); padding: 12px 14px; border-radius: 12px; margin-top: 16px; }
        .warning { background: rgba(245,158,11,0.08); border-color: #a16207; color: #facc15; }
        .alert { padding: 12px 14px; border-radius: 12px; margin-top: 16px; margin-bottom:10px ; border: 1px solid var(--border); }
        .alert-warning { background: rgba(250,204,21,0.08); border-color: #f59e0b; color: #facc15; box-shadow: 0 0 0 1px rgba(245,158,11,0.15) inset; }
        .divider { height: 1px; background: linear-gradient(90deg, transparent, rgba(250,204,21,0.35), transparent); border: 0; margin: 8px 0; }

        html, body, h1, h2, h3, h4, h5, h6, p, a, button, input, select, textarea, .btn, .file-pill, .stat, .notice {
            font-family: Inter, system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
        }

        .leaflet-container, .leaflet-control, .leaflet-popup, .leaflet-tooltip {
            font-family: inherit !important;
        }
        .site-footer { margin-top: 14px; text-align: center; color: var(--muted); font-size: 12px; }
        .site-footer a { color: var(--accent-2); text-decoration: none; }
        .site-footer a:hover { text-decoration: underline; }
    </style>
</head>
<body>
    <div class="container">
        <div class="site-brand"><h1 class="brand-title"></h1></div>
        
        <div class="card">
            <div class="header">
                <h2 class="title">Upload Result</h2>
                <p class="subtitle">EXIF GPS extraction summary for your photo.</p>
            </div>
            <div class="content">
                <div class="file-row">
                    <span class="file-pill">File: <strong><c:out value="${fileName}" /></strong></span>
                </div>

                <c:choose>
                    <c:when test="${hasLocation}">
                        <div class="grid">
                            <div class="stat">
                                <div class="label">Latitude</div>
                                <div class="value"><fmt:formatNumber value="${latitude}" maxFractionDigits="6" /></div>
                            </div>
                            <div class="stat">
                                <div class="label">Longitude</div>
                                <div class="value"><fmt:formatNumber value="${longitude}" maxFractionDigits="6" /></div>
                            </div>
                            <div class="stat">
                                <div class="label">Place</div>
                                <div class="value" id="placeValue">Fetching…</div>
                            </div>
                        </div>

                        <div class="views">
                            <div class="view-card">
                                <div class="section-title">Map</div>
                                <div id="map" role="region" aria-label="Map preview"></div>
                            </div>
                            
                            <div class="divider" aria-hidden="true"></div>
                            
                            <div class="view-card">
                                <div class="section-title" style="margin-top:-15px">Street View</div>
                                <div id="pano" role="region" aria-label="Street View panorama"></div>
                                <div id="panoNotice" class="alert alert-warning" style="display:none" role="status"></div>
                            </div>
                        </div>

						<div class="divider" aria-hidden="true"></div>
						
                        <div class="actions">
                            <a class="btn btn-primary" target="_blank" rel="noopener" href="https://maps.google.com/?q=${latitude},${longitude}">Open in Google Maps</a>
                            <a class="btn btn-ghost" target="_blank" rel="noopener" href="https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=${latitude},${longitude}">Open in Street View</a>
                            <button class="btn btn-ghost" type="button" onclick="copyCoords()">Copy coordinates</button>
                            <a class="btn btn-ghost" href="index.html">Try another photo</a>
                        </div>

                        <div class="notice">Tip: Coordinates are approximate; accuracy depends on the device and settings used when the photo was taken.</div>

                        <script>
                            // Initialize Street View with fallback to nearest panorama
                            function initialize() {
                                var lat = ${latitude};
                                var lon = ${longitude};
                                var el = document.getElementById('pano');
                                if (!el || typeof google === 'undefined' || !google.maps) return;

                                var service = new google.maps.StreetViewService();
                                var original = new google.maps.LatLng(lat, lon);
                                service.getPanorama({ location: original, radius: 100 }, function(result, status){
                                    if (status === google.maps.StreetViewStatus.OK) {
                                        var panoLoc = result.location.latLng;
                                        var heading = (google.maps.geometry && google.maps.geometry.spherical)
                                            ? google.maps.geometry.spherical.computeHeading(panoLoc, original)
                                            : 165;
                                        new google.maps.StreetViewPanorama(el, {
                                            position: panoLoc,
                                            pov: { heading: heading, pitch: 0 },
                                            zoom: 1
                                        });
                                        var dist = (google.maps.geometry && google.maps.geometry.spherical)
                                            ? Math.round(google.maps.geometry.spherical.computeDistanceBetween(panoLoc, original))
                                            : null;
                                        if (dist && dist > 0) {
                                            var note = document.getElementById('panoNotice');
                                            note.textContent = 'Moved to nearest panorama (' + dist + ' m away).';
                                            note.style.display = 'block';
                                        }
                                    } else {
                                        el.style.display = 'none';
                                        var note = document.getElementById('panoNotice');
                                        note.textContent = 'Street View is not available near these coordinates.';
                                        note.style.display = 'block';
                                    }
                                });
                            }

                            function copyCoords() {
                                var lat = ${latitude};
                                var lon = ${longitude};
                                var text = lat.toFixed(6) + ', ' + lon.toFixed(6);
                                if (navigator.clipboard && navigator.clipboard.writeText) {
                                    navigator.clipboard.writeText(text).then(function(){ showToast('Coordinates copied to clipboard'); });
                                } else {
                                    // Fallback
                                    var ta = document.createElement('textarea');
                                    ta.value = text; document.body.appendChild(ta); ta.select();
                                    try { document.execCommand('copy'); showToast('Coordinates copied to clipboard'); }
                                    finally { document.body.removeChild(ta); }
                                }
                            }

                            function showToast(msg) {
                                var t = document.getElementById('toast');
                                t.textContent = msg; t.style.display = 'block';
                                clearTimeout(window.__toastTimer);
                                window.__toastTimer = setTimeout(function(){ t.style.display = 'none'; }, 1800);
                            }
                        </script>
                        <script async="" defer="" src="https://maps.googleapis.com/maps/api/js?key=AIzaSyC1CIkuPrRD6xqwTwXHX23TLa11wdOPlqI&amp;libraries=geometry&amp;callback=initialize"></script>
                        <script>
                            (function(){
                                var lat = ${latitude};
                                var lon = ${longitude};
                                var map = L.map('map').setView([lat, lon], 13);
                                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                                    attribution: '© OpenStreetMap contributors'
                                }).addTo(map);
                                L.marker([lat, lon]).addTo(map).bindPopup('Photo taken here').openPopup();

                                // Reverse geocode to get place name (Nominatim)
                                var url = 'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=' + encodeURIComponent(lat) + '&lon=' + encodeURIComponent(lon) + '&zoom=14&addressdetails=1&accept-language=en';
                                fetch(url, { headers: { 'Accept': 'application/json' } })
                                    .then(function(r){ return r.ok ? r.json() : Promise.reject(new Error('HTTP ' + r.status)); })
                                    .then(function(data){
                                        var addr = data && data.address ? data.address : {};
                                        var locality = addr.neighbourhood || addr.suburb || addr.hamlet || addr.village || addr.town || addr.city || addr.county;
                                        var region = addr.state || addr.region;
                                        var country = addr.country;
                                        var name = [locality, region, country].filter(Boolean).join(', ');
                                        if (!name && data && data.display_name) name = data.display_name;
                                        document.getElementById('placeValue').textContent = name || 'Unknown';
                                    })
                                    .catch(function(){ document.getElementById('placeValue').textContent = 'Unknown'; });
                            })();
                        </script>
                    </c:when>
                    <c:otherwise>
                        <div class="stat">
                            <div class="label">Status</div>
                            <div class="value">No GPS location found</div>
                        </div>
                        <div class="notice warning">This image does not contain GPS EXIF data. Some platforms strip location from photos for privacy. Try another image, or ensure location tagging is enabled on your camera.</div>
                        <div class="actions">
                            <a class="btn btn-ghost" href="index.html">Back to upload</a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        <div class="site-footer">© <span id="year"></span> <a href="https://www.instagram.com/nikhilthesingh/" target="_blank" rel="noopener">Nikhil Kumar</a> • <a href="https://www.instagram.com/nikhilthesingh/" target="_blank">Contact</a></div>
    </div>
    <div id="toast" class="notice"></div>
    <script>
        (function(){
            var y = new Date().getFullYear();
            var el = document.getElementById('year');
            if (el) el.textContent = y;
        })();
    </script>
</body>
</html>