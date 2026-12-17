const API_URL = "http://127.0.0.1:8000/api";

// Oturum açmış kullanıcı bilgisini al
function getAktifKullanici() {
    const veri = localStorage.getItem("otoBakimKullanici");
    return veri ? JSON.parse(veri) : null;
}

// Oturum bilgisini kaydet
function setAktifKullanici(kullanici) {
    localStorage.setItem("otoBakimKullanici", JSON.stringify(kullanici));
}

// Çıkış yap
function cikisYap() {
    localStorage.removeItem("otoBakimKullanici");
    window.location.href = "index.html";
}


// Navbar'daki kullanıcı durumunu ve yetki menüsünü güncelle
function navbarGuncelle() {
    const user = getAktifKullanici();
    const userAlan = document.getElementById("nav-user");
    const adminLink = document.querySelector('a[href="admin.html"]');

    // Sadece rolü 'Admin' olan kullanıcı Yönetim sekmesini görebilir
    if (adminLink) {
        adminLink.style.display = (user && user.Rol === "Admin") ? "inline" : "none";
    }

    if (!userAlan) return;

    if (user) {
        userAlan.innerHTML = `
            <div class="nav-user-content">
                <span class="nav-user-name" id="nav-user-name"></span>
                <span class="nav-avatar" aria-hidden="true">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="8" r="3.5"></circle>
                        <path d="M5.5 20a6.5 6.5 0 0 1 13 0"></path>
                    </svg>
                </span>
                <span class="nav-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"></path>
                        <path d="M10 21h4"></path>
                    </svg>
                </span>
                <button class="nav-logout" type="button" onclick="cikisYap()">Çıkış</button>
            </div>
        `;
        userAlan.querySelector("#nav-user-name").textContent = `Merhaba, ${user.AdSoyad}`;
    } else {
        userAlan.innerHTML = `<span class="nav-guest">Misafir</span>`;
    }
}

document.addEventListener("DOMContentLoaded", navbarGuncelle);