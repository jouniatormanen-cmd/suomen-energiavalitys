# SEV liidipäivityksen syöte
Tähän JSON-taulukkoon lisätään vain julkisista lähteistä löydettyjä, alustavasti profiloituja yritys- ja aluekohteita. Älä lisää yksityishenkilöiden yhteystietoja.
Pakolliset kentät: lead_code (pysyvä yksilöllinen tunniste), name, kind, province, segment, source_url.
GitHub Actions tarkistaa maakunnan, määrittää myyntialueen ja lisää uudet kohteet Supabaseen suoraan Intran rekisteriin tilassa approved/potential. Olemassa olevia kohteita tai myyntitiloja ei ylikirjoiteta.
Työnkulku tarvitsee GitHub-repon salaisuudet SEV_SUPABASE_URL ja SEV_SUPABASE_SERVICE_ROLE_KEY. Jälkimmäistä ei saa koskaan lisätä koodiin tai verkkosivulle.
**Huom:** ajastus synkronoi vain tässä tiedostossa olevat kohteet. ChatGPT:n automaattista verkkokartoitusta ei ole kytketty kirjoittamaan tähän tiedostoon.