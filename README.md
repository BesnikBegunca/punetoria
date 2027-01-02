# MegaTools

Aplikacion iOS (Flutter) për shitjen e veglave të punës: kërkim, kategori, oferta, të preferuarat, shporta dhe porosia me WhatsApp ose SMS.

<p>
<img src="../../raw/screenshots/1_kreu.png" width="200" alt="Kreu">
<img src="../../raw/screenshots/2_veglat.png" width="200" alt="Veglat">
<img src="../../raw/screenshots/3_produkti.png" width="200" alt="Produkti">
<img src="../../raw/screenshots/4_shporta.png" width="200" alt="Shporta">
</p>

## Si funksionon porosia

Aplikacioni nuk ka server. Blerësi e mbush shportën, shkruan adresën dhe porosia hapet e gatshme në WhatsApp ose SMS drejt numrit të dyqanit. Emri, telefoni dhe adresa ruhen vetëm në telefonin e blerësit.

## Paneli i adminit

Në aplikacion: **Porositë → Hyrja e dyqanit**. Hyn me një çelës të GitHub-it (fine-grained token) që ka vetëm `Contents: Read and write` për këtë repo. Çelësi ruhet në Keychain të telefonit; asnjë çelës nuk është në kod.

Nga paneli shtohen dhe ndryshohen produktet, fotot, çmimet, zbritjet, banerët, kategoritë, numri dhe dërgesa. Çdo ruajtje është një commit:

- të dhënat te [`app/assets/katalogu.json`](app/assets/katalogu.json)
- fotot te `fotot/` (zvogëlohen dhe u hiqen vendndodhja e të dhënat e telefonit)

Blerësit i marrin ndryshimet kur e hapin aplikacionin, pa version të ri. Katalogu mund të ndryshohet edhe me dorë: `price` është çmimi që paguhet, `oldPrice` ai para zbritjes, `new` shenja "Risi", `hidden` e fsheh produktin.

Derisa `shop.phone` është bosh, aplikacioni nuk pranon porosi. Veglat dhe çmimet që erdhën me projektin janë shembuj.

## TestFlight

1. Në App Store Connect krijo aplikacionin me Bundle ID `com.besnikbegunca.megatools`.
2. Te Settings → Secrets and variables → Actions shto `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` dhe `ASC_KEY_P8`.
3. Actions → **iOS → TestFlight** → Run workflow.

## Në Mac

```bash
cd app && bash setup_ios.sh && flutter run
```

Fonti Archivo është nën licencën SIL OFL ([`app/assets/fonts/OFL.txt`](app/assets/fonts/OFL.txt)).
