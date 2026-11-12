### 1. High Concept & Core Loop

* **Genere:** Shoot 'em up (shmup) a scorrimento diagonale forzato in falsa prospettiva 3D (isometrica).
* **Core Fantasy:** Pilotare un caccia spaziale d'assalto attraverso una fortezza asteroide fortificata, schivando difese terrestri e aeree per abbattere un super-robot finale.
* **Core Loop (ciclo di 60-90 secondi):**
1. **Navigazione spaziale 3D:** Allineare l'altitudine e la posizione orizzontale della nave rispetto agli ostacoli fisici (muri, torrette) e ai proiettili nemici.
2. **Ingaggio e Gestione Risorse:** Distruggere bersagli a terra (serbatoi di carburante) per mantenere attivo il timer vitale, bilanciando il rischio di volare basso.
3. **Transizione di Fase:** Uscire dalla fortezza -> Combattimento dogfight nello spazio aperto -> Entrata nella seconda fortezza -> Boss Fight.

---

### 2. Architettura Spaziale e Percezione della Profondità (Il vero capolavoro di design)

Su uno schermo 2D piatto senza motori poligonali, il problema principale dell'isometria (angolo fisso a ~30° dall'alto-destra verso il basso-sinistra) è l'**ambiguità percettiva**: il giocatore non sa a che altezza si trova rispetto agli oggetti. I designer di Sega risolsero il problema con un sistema ridondante a **quattro livelli di feedback visivo**:

1. **L'Altimetro HUD (Sinistra dello schermo):** Una barra verticale graduata con le lettere `H` (High) e `L` (Low) e un cursore che mostra la quota esatta della nave.
2. **Ombra Proiettata a Terra:** La navicella proietta costantemente un'ombra scura sul pavimento della fortezza direttamente sotto di sé. Più l'ombra è vicina allo sprite della nave, più la nave è bassa. Quando la nave vola nello spazio aperto (Fase 2), l'ombra sparisce, aumentando drasticamente la difficoltà di lettura spaziale.
3. **Variazione Cromatica della Nave:** Quando la nave raggiunge l'altitudine minima (`L`), la palette dello sprite cambia leggermente tonalità (un tint rossastro/arancio) come avviso periferico immediato di pericolo di collisione col suolo.
4. **Occlusione degli Sprite (Z-Sorting):** Gli ostacoli verticali (muri laser, torri) disegnano le loro sommità sopra o sotto lo sprite della nave in base alla coordinata $Z$ calcolata, insegnando al giocatore a leggere le intersezioni visive.

---

### 3. Controlli e Fisica del Movimento

* **Input:** Un joystick a 8 direzioni (configurato in stile cloche: tirare giù = salire di quota, spingere su = scendere di quota — invertibile nei dip-switch del cabinato) + 1 pulsante di fuoco (laser doppio).
* **Assi di Movimento:**
* **Asse $X$ (Sinistra/Destra):** Sposta la nave lateralmente lungo il corridoio della fortezza.
* **Asse $Z$ (Su/Giù - Altitudine):** Modifica la quota verticale.
* **Asse $Y$ (Profondità):** Non controllabile. Lo scorrimento è automatico e costante verso l'angolo in basso a sinistra dello schermo.


* **Sistemi di Mira (Aiming Assist implicito):** Non essendoci un mirino tradizionale, il fuoco del giocatore viaggia lungo una linea retta parallela all'asse di scorrimento alla *stessa esatta quota $Z$* della nave. Per colpire un bersaglio a terra, il giocatore deve scendere alla quota minima (`L`). Per colpire un caccia nemico in volo, deve pareggiare la sua quota usando i colpi stessi come traccianti visivi (se i laser passano "sopra" o "sotto" il nemico, il giocatore corregge la quota).

---

### 4. Struttura del Livello (Level Design & Pacing)

Un intero "giro" (Loop) di zax è diviso in **4 fasi distinte**, progettate per alternare tensione claustrofobica e riflessi puri:

| Fase | Ambientazione | Meccaniche Dominanti & Sfide | Pacing |
| --- | --- | --- | --- |
| **1. Prima Fortezza** | Base asteroide con pavimento a griglia | Navigazione di precisione: bisogna passare dentro strette feritoie nei muri di cinta, evitare campi di forza laser intermittenti e distruggere torrette e silos. | Alta tensione, lettura spaziale rigorosa. |
| **2. Spazio Aperto** | Vuoto cosmico (nessun pavimento/ombra) | Dogfight puro contro squadriglie di caccia nemici. Senza ombra a terra, il giocatore deve affidarsi solo all'altimetro HUD e all'allineamento dei colpi. | Ritmo veloce, focus sui riflessi. |
| **3. Seconda Fortezza** | Base più stretta e densa | Simile alla Fase 1, ma con muri più ravvicinati, postazioni missilistiche che sparano proiettili traccianti verticali (dal basso verso l'alto) e meno spazio di manovra. | Climax di difficoltà pre-boss. |
| **4. Boss Arena (zax)** | Piazzale finale della fortezza | Scontro contro il robot **zax**. | Picco adrenalinico, test di abilità. |

---

### 5. Tassonomia delle Entità (Nemici, Ostacoli e Risorse)

#### Risorse & Meccanica di Pressione

* **Serbatoi di Carburante (Fuel Tanks):** Cilindri posizionati a terra. Il giocatore ha una barra del carburante (`FUEL`) che cala costantemente. Distruggere un serbatoio ripristina una porzione di carburante e assegna punti (300 pt). *Design Insight:* Questo impedisce al giocatore di "camperare" in alto (`H`), dove si è al sicuro da quasi tutte le difese terrestri, costringendolo a scendere costantemente nella zona di pericolo (`L`).

#### Ostacoli Ambientali

* **Muri di Cinta con Feritoie:** Muri indistruttibili che attraversano tutto il corridoio. Presentano varchi a quote specifiche (a volte alti, a volte bassi). Sbagliare la quota significa schiantarsi istantaneamente.
* **Barriere Laser:** Muri energetici che si accendono e spengono a intervalli regolari, introducendo un elemento di *timing*.

#### Nemici

* **Postazioni Contraeree (Gun Emplacements):** Torrette fisse a terra che sparano orizzontalmente lungo il corridoio.
* **Silos Missilistici:** Lanciano missili verticalmente verso l'alto quando il giocatore si avvicina. Costringono a un movimento rapido sull'asse $X$ o a una cabrata improvvisa.
* **Antenne Radar:** Bersagli statici ad alto punteggio (1000 pt); distruggerle riduce il numero di caccia nemici nella fase successiva (meccanica nascosta di *risk-reward*).
* **Caccia Nemici (Enemy Fighters):** Compaiono nello spazio aperto e in pattuglia. Volano a diverse altitudini e sparano raffiche frontali. Un indicatore acustico (un "bip" crescente) avvisa quando un caccia sta allineando la propria quota a quella del giocatore.

#### Il Boss: zax

* Un enorme robot meccanico armato di un cannone lanciamissili sul braccio.
* **Pattern:** Si sposta lateralmente (asse $X$) allineandosi alla posizione del giocatore e lancia un missile teleguidato di grandi dimensioni.
* **Condizione di Vittoria:** Colpire il lanciamissili stesso (6 colpi diretti) prima che il missile venga lanciato, oppure distruggere il missile in volo e poi colpire il robot. Abbattere il lanciamissili fa esplodere l'intero robot (1000+ punti e bonus carburante).

---

### 6. UI, Audio Design e Feedback Sensoriale

* **Interfaccia (HUD):** Minimalista e funzionale. Punteggio in alto, vite residue (mini-navicelle), barra `FUEL` in basso e l'iconico altimetro verticale a sinistra.
* **Audio Design:** In assenza di una colonna sonora musicale continua (tipica dell'epoca per risparmiare cicli CPU e non affaticare), l'audio è interamente **diegetico e funzionale**:
* Un ronzio continuo del motore che cambia leggermente intonazione.
* Un segnale acustico specifico quando il carburante scende sotto la soglia critica.
* Un trillo d'allarme quando un nemico aggancia la stessa altitudine del giocatore (fondamentale per compensare i limiti della vista isometrica).



---

### 7. Progressione e Difficoltà (Loop System)

Come da standard arcade del periodo, zax non ha una fine narrativa: una volta sconfitto il boss, il gioco ricomincia dal Livello 1 aumentando la velocità di scorrimento, la cadenza di fuoco nemica e riducendo il margine di errore sulle feritoie dei muri (i varchi diventano più stretti in termini di tolleranza sull'asse $Z$).

