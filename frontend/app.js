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
            <span style="color:#2ecc71; margin-right:10px;">Merhaba, ${user.AdSoyad}</span>
            <button class="secondary" style="padding:0.4rem 0.8rem; font-size:0.85rem;" onclick="cikisYap()">Çıkış</button>
        `;
    } else {
        userAlan.innerHTML = `<span style="color:#888;">Misafir</span>`;
    }
}

document.addEventListener("DOMContentLoaded", navbarGuncelle);