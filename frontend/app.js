const API_URL = "http://127.0.0.1:8000/api";

function escapeHtml(value) {
    return String(value ?? "").replace(/[&<>"']/g, character => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[character]);
}

function bildirimGoster(mesaj, tur = "info", sure = 4000) {
    let container = document.getElementById("toast-container");
    if (!container) {
        container = document.createElement("div");
        container.id = "toast-container";
        container.className = "toast-container";
        container.setAttribute("aria-live", "polite");
        container.setAttribute("aria-relevant", "additions");
        document.body.appendChild(container);
    }

    const toast = document.createElement("div");
    const desteklenenTurler = ["success", "error", "warning", "info"];
    const toastTuru = desteklenenTurler.includes(tur) ? tur : "info";
    toast.className = `toast toast--${toastTuru}`;
    toast.setAttribute("role", toastTuru === "error" ? "alert" : "status");
    toast.textContent = String(mesaj ?? "");
    container.appendChild(toast);

    requestAnimationFrame(() => toast.classList.add("is-visible"));
    window.setTimeout(() => {
        toast.classList.remove("is-visible");
        toast.addEventListener("transitionend", () => toast.remove(), { once: true });
        window.setTimeout(() => toast.remove(), 350);
    }, Math.max(1000, sure));

    return toast;
}

class ApiIstekHatasi extends Error {
    constructor(message, status = 0) {
        super(message);
        this.name = "ApiIstekHatasi";
        this.status = status;
    }
}

async function apiIstek(url, options = {}) {
    let response;
    try {
        response = await yerelFetch(url, options);
    } catch (error) {
        bildirimGoster("Sunucuya bağlanılamadı. Bağlantınızı kontrol edip tekrar deneyin.", "error");
        throw new ApiIstekHatasi("API isteği sırasında ağ hatası oluştu.");
    }

    if (!response.ok) {
        let message = `İstek başarısız oldu (${response.status}).`;
        try {
            const body = await response.clone().json();
            if (body && typeof body.detail === "string") message = body.detail;
            else if (body && typeof body.mesaj === "string") message = body.mesaj;
        } catch {
            // Yanıt JSON değilse genel HTTP hata mesajı kullanılır.
        }
        bildirimGoster(message, "error");
        throw new ApiIstekHatasi(message, response.status);
    }

    return response;
}

async function butonYukle(buton, islem, yukleniyorMetni = "İşleniyor...") {
    if (!buton || buton.disabled) return;

    const oncekiIcerik = buton.innerHTML;
    const oncekiAriaBusy = buton.getAttribute("aria-busy");
    buton.disabled = true;
    buton.classList.add("is-loading");
    buton.setAttribute("aria-busy", "true");
    buton.textContent = yukleniyorMetni;

    try {
        return await islem();
    } catch (error) {
        if (!(error instanceof ApiIstekHatasi)) {
            console.error("İşlem tamamlanamadı:", error);
            bildirimGoster("İşlem tamamlanamadı. Lütfen tekrar deneyin.", "error");
        }
        return null;
    } finally {
        buton.innerHTML = oncekiIcerik;
        buton.disabled = false;
        buton.classList.remove("is-loading");
        if (oncekiAriaBusy === null) {
            buton.removeAttribute("aria-busy");
        } else {
            buton.setAttribute("aria-busy", oncekiAriaBusy);
        }
    }
}

const yerelFetch = window.fetch.bind(window);
window.fetch = async function (...args) {
    try {
        return await yerelFetch(...args);
    } catch (error) {
        bildirimGoster("Sunucuya bağlanılamadı. Bağlantınızı kontrol edip tekrar deneyin.", "error");
        throw error;
    }
};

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
                <span class="nav-user-name" id="nav-user-name">Merhaba, ${escapeHtml(user.AdSoyad)}</span>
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
    } else {
        userAlan.innerHTML = `<span class="nav-guest">Misafir</span>`;
    }
}

document.addEventListener("DOMContentLoaded", navbarGuncelle);