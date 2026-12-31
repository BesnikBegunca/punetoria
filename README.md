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

## Ndrysho veglat, çmimet dhe numrin

Gjithçka është në [`app/assets/katalogu.json`](app/assets/katalogu.json). Ndryshoje në GitHub dhe telefonat e marrin kur hapet aplikacioni, pa version të ri.

- `shop.phone`: numri i dyqanit me prefiks, p.sh. `+383 44 123 456`. **Derisa është bosh, aplikacioni nuk pranon porosi.**
- `shop.deliveryFee`: çmimi i dërgesës. `shop.pickupAddress`: adresa e dyqanit.
- `oldPrice`: çmimi para zbritjes. Vegla del vetë te “Në ofertë” me përqindjen. `new: true` i vë shenjën “Risi”.
- `banners`: banerët te Kreu. `category` është `id` e kategorisë që hapet, bosh hap të gjitha.
- `image`: emri i një vizatimi në `app/assets/vegla/` ose adresa `https://` e një fotoje.

Veglat, çmimet dhe të dhënat teknike që janë tani në katalog janë shembuj.

## TestFlight

1. Në App Store Connect krijo aplikacionin me Bundle ID `com.besnikbegunca.megatools`.
2. Te Settings → Secrets and variables → Actions shto `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` dhe `ASC_KEY_P8`.
3. Actions → **iOS → TestFlight** → Run workflow.

## Në Mac

```bash
cd app && bash setup_ios.sh && flutter run
```

Fonti Archivo është nën licencën SIL OFL ([`app/assets/fonts/OFL.txt`](app/assets/fonts/OFL.txt)).
