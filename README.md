# Mikrokontrollerien ohjelmointi -kurssin projektityö

Projektityössä ohjelmoidaan ATmega4809 mikrokontrollerilla yksinkertainen jännitemittari assembly-ohjelmointikielellä. Projekti on Tampereen ammattikorkeakoulun Mikrokontrollerien ohjelmointi -kurssin harjoitustyö.

## Toiminta ##
Mikrokontrolleri mittaa potentiometrin jännitettä välillä 0-VDD ja skaalaa sen kahdelle 7-segmenttinäytölle välille 0-99. Mikrokontrollerissa olevalla napilla on kolme funktiota:
* 7-segmenttinäytön kirkkauden säätö (lyhyt painallus)
* Mikrokontrollerin sammuttaminen (power-down) (2 s painallus)
* Power-down -tilasta herääminen

### ADC ###
Lukeminen tapahtuu laittamalla adc ensin päälle, aloittamalla mittaus, odottamalla sen valmistumista, jälkiprosessoinnilla (jako 64 ja skaalaus 0-1023 -> 0-99) ja lopulta tallennuksella näytöille. ADC-lohko on päällä vain mittauksen ajan, eli se ei käytä ollenkaan virtaa suurimman osan ajasta. Mittauksia otetaan neljä kertaa sekunnissa.

### Nappi ###
Nappi toimii keskeytyksellä. Nappikeskeytyksessä käynnistetään TCA0-ajastin, joka 50 ms päästä laukaisee toisen keskeytyksen, jonka sisällä hoidetaan napin toiminnallisuus ja debounce. Nappi käynnistää TCB0-ajastimen vain jos mikrokontrolleri on täysin hereillä (wide_awake-muuttuja).

### Multipleksaus ###
7-segmenttinäytön multipleksaus hoituu TCB0-ajastinkeskeytystä hyödyntäen. TCB0-ajastimen pituus on vakio, ja se on 50 ms. Kirkkauden säätö aloittaa TCB1-ajastimen pwm_ticks-muuttujan pituiseksi ajaksi, jonka jälkeen TCB1-keskeytys sammuttaa näytön ennen kuin seuraava TCB0-keskeytys alkaa. Jos kirkkaus on täydessä kirkkaudessa, niin ennenaikaista sammutusta ei toteuteta, jolloin kyseessä oleva digitti sammuu vasta kun seuraava digitti sytytetään multipleksoinnin ansiosta.

### MAIN_LOOP ###
TCB0 herättää main loopin idle-tilasta, jolloin measure_count-muuttujaa ja vakiota MEASURE_TICKS verrataan. Jos ne ovat yhtäsuuret otetaan adc-mittaus. MEASURE_TICKS määrittää siis kuinka monta heräämissykliä on adc-mittausten välissä ja on säädettävissä helposti config.inc-tiedostossa. Tämän jälkeen tarkastetaan onko sleep_flag-muuttuja asetettu. Sen perusteella siirrytään syväuneen tai kevyeen uneen, joka jatkaa loopin normaalia toimintaa.

## Virransäästöominaisuudet ##
Ohjelmassa on kolme pääasiallista virransäästöominaisuutta.
* Syväuni (power-down)
* Kevyt uni (idle)
* I/O-pinnien puskuroinnin poisto

### Syväuni ###
Mikrokontrolleri on mahdollista sammuttaa painamalla nappia pitkään, jolloin näyttö sammutetaan ja oheislaitteet, sekä prosessori sammuvat. Virrankulutus syväunessa on noin 10 μA.

### Kevyt uni ###
Jännitemittauksien välillä mikrokontrolleri laitetaan kevyeeseen uneen, jolloin prosessori sammuu, mutta oheislaitteet pysyvät käynnissä. Jatkuva TCB0-keskeytys herättää prosessorinkevyestä unesta 5 ms välein.

### I/O-pinnien puskuroinnin poisto ###
Käyttämättömien pinnien puskurointi poistettiin, joka yhdessä kelluvien pinnien ja häiriön kanssa kuluttaisi turhaa virtaa, kun puskurit vaihtavat jatkuvasti tilaansa häiriöiden mukaan. Kelluvat pinnit ja puskurointi kuluttivat turhaa virtaa noin 3 mA, joka mitattiin syväunessa, ennen puskuroinnin poistoa.

## Piirikaavio ##
![](/docs/4809-jännitemittari.svg)

## Main loopin eteneminen

```mermaid
flowchart TD
    RESET([RESET]) --> INIT["Alustus:<br/>oheislaitteet käyttöön,<br/>sei = keskeytykset päälle"]
    INIT --> LOOP

    LOOP["Päälooppi<br/>TCB0 herättää 5 ms välein"] --> CNT["Mittauslaskuri +1"]
    CNT --> CHK{"ADC-mittausvuoro?"}
    CHK -- "ei vielä" --> SAVE["Laskuri talteen"]
    CHK -- "kyllä, 250 ms" --> ADC["adc_read:<br/>mittaa jännitteen ja päivittää disp_bufin"]
    ADC --> SAVE
    SAVE --> FLAG{"sleep_flag?"}

    FLAG -- "0 = normaali ajo" --> GUARD{"Herättääkö TCB0<br/>varmasti?"}
    GUARD -- "ei: TCB0 tai sen keskeytys pois" --> LOOP
    GUARD -- "kyllä" --> IDLE["IDLE-sleep<br/>TCB0 ja näyttö jatkavat"]
    IDLE --> W1["TCB0-keskeytys:<br/>mux piirtää seuraavan digitin"]
    W1 --> LOOP

    FLAG -- "1 = pitkä painallus" --> DOWN["Näyttö pimeäksi, TCB0 seis,<br/>odota napin vapautus"]
    DOWN --> PD["POWER-DOWN-sleep<br/>vain PA7 herättää"]
    PD --> W2["PA7-keskeytys:<br/>nappi painettu"]
    W2 --> WAKE["TCB0 takaisin päälle,<br/>näyttö palaa"]
    WAKE --> LOOP
```
