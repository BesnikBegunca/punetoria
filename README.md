# MegaTools Kosova

Aplikacion iOS (Flutter) për shitjen e veglave të punës. Veglat varen në një mur punëtorie: kur e prek njërën, ajo shkon në shportë dhe në mur i mbetet hija.

<p>
<img src="https://raw.githubusercontent.com/BesnikBegunca/punetoria/screenshots/1_kreu.png" width="200" alt="Kreu">
<img src="https://raw.githubusercontent.com/BesnikBegunca/punetoria/screenshots/2_veglat.png" width="200" alt="Veglat">
<img src="https://raw.githubusercontent.com/BesnikBegunca/punetoria/screenshots/3_produkti.png" width="200" alt="Produkti">
<img src="https://raw.githubusercontent.com/BesnikBegunca/punetoria/screenshots/4_shporta.png" width="200" alt="Shporta">
</p>

## Si funksionon porosia

Aplikacioni nuk ka server. Blerësi e mbush shportën, shkruan adresën dhe porosia hapet e gatshme në WhatsApp ose SMS drejt numrit të dyqanit. Emri, telefoni dhe adresa ruhen vetëm në telefonin e blerësit.

## Ndrysho veglat, çmimet dhe numrin

Gjithçka është në [`app/assets/katalogu.json`](app/assets/katalogu.json). Ndryshoje në GitHub dhe telefonat e marrin kur hapet aplikacioni, pa version të ri.

- `shop.phone`: numri i dyqanit me prefiks, p.sh. `+383 44 123 456`. **Derisa është bosh, aplikacioni nuk pranon porosi.**
- `shop.deliveryFee`: çmimi i dërgesës. `shop.pickupAddress`: adresa e dyqanit.
- `image`: emri i një vizatimi në `app/assets/vegla/` ose adresa `https://` e një fotoje.

Veglat, çmimet dhe të dhënat teknike që janë tani në katalog janë shembuj.

## TestFlight

1. Në App Store Connect krijo aplikacionin me Bundle ID `com.besnikbegunca.punetoria`.
2. Te Settings → Secrets and variables → Actions shto `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID` dhe `ASC_KEY_P8`.
3. Actions → **iOS → TestFlight** → Run workflow.

## Në Mac

```bash
cd app && bash setup_ios.sh && flutter run
```

Fonti Archivo është nën licencën SIL OFL ([`app/assets/fonts/OFL.txt`](app/assets/fonts/OFL.txt)).
