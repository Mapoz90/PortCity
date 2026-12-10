# PortCity

Progetto GameMaker (formato IDE 2024.2+). Apri **PortCity.yyp**.

La room di partenza è `rm_city` (cartella Rooms). C'è già un `obj_player` piazzato. Il resto della città (palazzi, auto, pedoni, telefoni) viene creato dal Creation Code della room.

## Controlli
- Frecce: cammina o guida
- Invio: entra / esci dall'auto
- Mouse sinistro: spara (anche dalla macchina, sparando dal finestrino)
- F vicino al telefono verde: accetta il lavoro

Serve GameMaker 2024.2 o successivo. Versioni più vecchie non leggono questo formato.

## Aggiunte in stile GTA2
- Tab o tasti 1-5: cambia arma (pistola, mitraglietta, fucile, lanciafiamme, lanciarazzi). Le armi si raccolgono sui marciapiedi.
- Ctrl: pugno. Shift: corri. Spazio: freno a mano. H: clacson. C: cambia stazione radio in auto. R: ricomincia dopo il game over. P: pausa. M: audio on/off. F11: schermo intero.
- Tre gang (Ovest, Centro, Est) con rispetto proprio. Telefoni colorati per gang: verde, viola, blu.
- Lavori dai telefoni: consegna, bersaglio, sopravvivenza, Kill Frenzy, furto d'auto.
- Polizia: stelle ricercato, agenti a piedi, posti di blocco, SWAT, arresto.
- HUD: radar in basso a sinistra, soldi, vite, moltiplicatore, arma, stelle, freccia verso l'obiettivo.
- Effetti: segni di gomma, fumo gomme, lampeggianti, fari, luci di stop, pioggia, ciclo giorno-notte, lampioni notturni.
- Suoni generati: armi, esplosioni, motore, sirena, clacson, pioggia.
- Oggetti da raccogliere: pronto soccorso, giubbotto antiproiettile, soldi, chiave inglese (ripara l'auto), stella tangente (500 dollari per azzerare il ricercato), cuore dorato (vita extra).
- Rispetto: sotto -30 la gang rifiuta i lavori e sotto -50 i suoi membri ti sparano; da 50 in su i suoi lavori pagano il 50% in più.
- In auto: mouse sinistro per sparare dal finestrino. Rubare un'auto della polizia porta il ricercato almeno a 3.
- Alla morte o all'arresto perdi metà dei soldi, che restano a terra e si possono recuperare.
