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
    RESET([RESET]) --> INIT["Alustus:<br/>input_disable, tca0_init, tcb0_init,<br/>sev_seg_init, button_init, adc_init<br/>sei"]
    INIT --> LOOP

    LOOP["MAIN_LOOP<br/>herää TCB0:sta 5 ms välein"] --> CNT["measure_count++"]
    CNT --> CHK{"count = 50?"}
    CHK -- "ei" --> SAVE["tallenna count"]
    CHK -- "kyllä, 250 ms" --> ADC["adc_read:<br/>64 näytettä, skaalaus 0..99,<br/>disp_buf, ADC pois päältä"]
    ADC --> SAVE
    SAVE --> FLAG{"sleep_flag?"}

    FLAG -- "0 = normaali" --> GUARD{"TCB0 käy ja<br/>keskeytys sallittu?"}
    GUARD -- "ei" --> LOOP
    GUARD -- "kyllä" --> IDLE["SLPCTRL = IDLE<br/>sleep"]
    IDLE --> W1["TCB0-keskeytys<br/>mux_7_seg piirtää digitin"]
    W1 --> LOOP

    FLAG -- "1 = nappia pidetty 2 s" --> DOWN["näyttö kiinni, TCB0 seis,<br/>odota napin vapautus + 20 ms"]
    DOWN --> PD["SLPCTRL = POWER-DOWN<br/>sleep"]
    PD --> W2["PA7-keskeytys<br/>nappi painettu"]
    W2 --> WAKE["SLPCTRL = 0,<br/>TCB0 takaisin päälle"]
    WAKE --> LOOP
```

`sleep_flag`in asettaa keskeytys, ei päälooppi: `__vector_6` (PA7) käynnistää TCA0:n,
jonka `__vector_7` laskee 40 × 50 ms ja asettaa lipun.

---

*Lisäoptimoinnit jotka eivät näy koodissa:*

- *BOD (brown-out detector) on fuusiobitti `SYSCFG0.BODCFG`. Oletuksena se valvoo koko ajan,
  myös unissa. Akkukäytössä se kannattaa laskea sampled 1.8 V -tilaan flash-vaiheessa
  (`avrdude -U fuse...` buildin jälkeen); penkkisyötöllä ei kiirettä.*
