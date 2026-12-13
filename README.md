# Mikrokontrollerien ohjelmointi -kurssin projektityö

Projektityössä ohjelmoidaan ATmega4809 mikrokontrollerilla yksinkertainen jännitemittari assembly-ohjelmointikielellä.

## Muistiinpanoja
### Seitsemänsegmenttinäytön kytkentä
Segmentti A --> PD0 \
... \
Segmentti G --> PD6 \
Piste --> PD7 \
\
Ensimmäinen digitti --> PC0 \
Toinen digitti --> PC1

### Jännitemittaus
Pinnistä PE1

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

`sleep_flag`in asettaa keskeytys, ei päälooppi: `__vector_6` (PA7) käynnistää TCA0:n,
jonka `__vector_7` laskee 40 × 50 ms ja asettaa lipun.

---

*Lisäoptimoinnit jotka eivät näy koodissa:*

- *BOD-alijännitesuoja (SYSCFG0.BODCFG-fuusiobitti) valvoo oletuksena jatkuvasti myös unettomissa tiloissa. Jos haluaa optimoida virrankäyttöä tämä on ilmainen muutos.*
