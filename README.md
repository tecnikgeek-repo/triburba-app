<!-- README generato da Dropbox/CLAUDE/dev/agpl-rollout/readme/genera_readme_app.py: modificare lì -->
<div align="center">

<img src="docs/vetrina.png" alt="triburba: Ogni quartiere una voce, insieme una città." width="100%">

<br><br>

<a href="https://play.google.com/store/apps/details?id=it.triburba.app"><img alt="Scarica da Google Play" src="https://img.shields.io/badge/Google%20Play-scarica%20gratis-01875f?style=for-the-badge&logo=googleplay&logoColor=white"></a> &nbsp; <a href="https://apps.apple.com/it/app/id6832613390"><img alt="Scarica da App Store" src="https://img.shields.io/badge/App%20Store-scarica%20gratis-0d96f6?style=for-the-badge&logo=appstore&logoColor=white"></a>

<br><br>

<a href="COPYING"><img alt="Licenza AGPL-3.0" src="https://img.shields.io/badge/licenza-AGPL--3.0-16a34a?style=for-the-badge"></a> <img alt="Android" src="https://img.shields.io/badge/Android-telefono%20%C2%B7%20tablet-3DDC84?style=for-the-badge&logo=android&logoColor=white"> <img alt="iPhone" src="https://img.shields.io/badge/iPhone-iPhone%20%C2%B7%20iPad-111827?style=for-the-badge&logo=apple&logoColor=white"> <img alt="Versione" src="https://img.shields.io/github/v/tag/tecnikgeek-repo/triburba-app?label=versione&style=for-the-badge&color=e0663a"> <img alt="Zero pubblicità" src="https://img.shields.io/badge/pubblicit%C3%A0-zero-0f172a?style=for-the-badge">

</div>

---

## ✨ Cosa fa

<table>
<tr>
<td width="50%" valign="top">

### 🏘️&nbsp; La tua tribù
Scegli il quartiere dove abiti: due vicini già confermati garantiscono per te e puoi scrivere.

</td>
<td width="50%" valign="top">

### 📰&nbsp; Il feed
Per te, Quartiere, Municipalità, Napoli, Area metropolitana, Persone.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🥁&nbsp; Tam-tam
Fai girare un post agli altri quartieri o rilancialo a tutta Napoli: arriva quando lo rilanciano residenti di quartieri diversi.

</td>
<td width="50%" valign="top">

### 🗺️&nbsp; Mappa delle tribù
Le forme vere dei quartieri accesi; i comuni si accendono quando li chiede abbastanza gente.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 💬&nbsp; Reazioni e commenti
Reazioni animate, risposte, menzioni (`@nome`, `@tribu`), testo in grassetto e a colori, foto e vocali.

</td>
<td width="50%" valign="top">

### 🔔&nbsp; Notifiche istantanee
Commenti, reazioni, menzioni, garanzie e tam-tam, appena succedono.

</td>
</tr>
</table>

## 📱 Com'è fatta

<div align="center">

<table align="center">
<tr>
<td align="center" valign="top"><img src="docs/schermata-1.png" width="200" alt="Benvenuto"><br><sub><b>Benvenuto</b></sub></td>
<td align="center" valign="top"><img src="docs/schermata-2.png" width="200" alt="Per te"><br><sub><b>Per te</b></sub></td>
<td align="center" valign="top"><img src="docs/schermata-3.png" width="200" alt="Post"><br><sub><b>Post</b></sub></td>
</tr>
<tr>
<td align="center" valign="top"><img src="docs/schermata-4.png" width="200" alt="Quartiere"><br><sub><b>Quartiere</b></sub></td>
<td align="center" valign="top"><img src="docs/schermata-5.png" width="200" alt="Mappa delle tribù"><br><sub><b>Mappa delle tribù</b></sub></td>
<td align="center" valign="top"><img src="docs/schermata-6.png" width="200" alt="Tam-tam"><br><sub><b>Tam-tam</b></sub></td>
</tr>
<tr>
<td align="center" valign="top"><img src="docs/schermata-7.png" width="200" alt="Profilo"><br><sub><b>Profilo</b></sub></td>
</tr>
</table>

</div>

## 🔒 I tuoi dati

- **Account:** serve per scrivere: nome, email e quartiere. L'account si elimina dall'app quando vuoi, con tutti i tuoi dati.
- **Sicurezza:** blocca e segnala persone e commenti; i commenti segnalati da più residenti spariscono da soli in attesa della moderazione.
- **Notifiche push:** con Firebase: senza `android/app/google-services.json` (non incluso nel repository) l'app funziona lo stesso e le notifiche restano nella scheda Notifiche.

Nessuna pubblicità, nessun abbonamento: triburba è gratis, per tutti.

## 📥 Installazione

- **Android** — da [Google Play](https://play.google.com/store/apps/details?id=it.triburba.app): si installa e si aggiorna come ogni altra app.
- **iPhone e iPad** — da [App Store](https://apps.apple.com/it/app/id6832613390).
- **Piattaforme:** Android e iPhone. C'è anche la versione web su [triburba.it](https://triburba.it).

<details>
<summary><b>🛠️ Compilare dal codice sorgente</b></summary>

<br>

Serve [Flutter](https://flutter.dev) (versione indicata in `.github/workflows/android.yml`):

```bash
flutter pub get
flutter test
flutter build apk --release
```

Senza la variabile `ANDROID_KEYSTORE` l'APK si firma con la chiave di debug di Flutter.

</details>

## 📜 Licenza

**triburba** è software libero: © 2026 Pietro De Filippis (TecnikGeek), licenza
**[GNU Affero General Public License v3.0](COPYING)**. Puoi usarlo, studiarlo, modificarlo e condividerlo; è
fornito **così com'è, senza alcuna garanzia**.

> Il nome «triburba» e il logo non sono coperti dalla licenza (AGPL sez. 7): una versione modificata deve avere un nome diverso. Caratteri Inter e Bricolage Grotesque (SIL Open Font License, in `assets/font/`), emoji animate Noto (Apache 2.0).

---

<div align="center">

**Ogni quartiere una voce, insieme una città.** · [triburba.it](https://triburba.it)

<sub>Creata da <a href="https://pietrodefilippis.it">Pietro De Filippis · TecnikGeek</a> — Webmaster & UX/UI Designer</sub>

</div>
