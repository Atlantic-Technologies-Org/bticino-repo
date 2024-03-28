/*
 *  Autore: 		Ernst & Young
 *	Data creazione:	29/06/2009	 
 *	Descrizione: 	Controller per il carimento dei Preventivi
 *
 *	Modifica:		11/12/2012:ABorsani:aggiunta colonna per totale materiale UPS 
 *	
 */
public class Preventivo_Carica extends Page_Carica {

  // Testata preventivo, inizia con '#'   
  private static Integer COD_FTC = 1;
  private static Integer ID_CLIENTE_SFDC = 2;
  private static Integer RAG_SOC_CLIENTE_TIPRE = 3;
  private static Integer COD_PREV = 4;
  private static Integer DESCR_PREV = 5;
  private static Integer DATA_PREV = 6;
  private static Integer DESCR_LIST = 7;
  private static Integer VAL_LIST = 8;
  private static Integer NOTE_PREV = 9;
  private static Integer TOT_BT= 10;
  private static Integer TOT_LG = 11;
  private static Integer TOT_ZUC = 12;
  private static Integer TOT_CABLOFIL = 13;
  private static Integer TOT_ORTRONICS = 14;
  private static Integer TOT_QMC = 15;
  private static Integer MAN_ORE = 16;
  private static Integer MAN_MIN = 17;
  private static Integer MAN_COSTO = 18;
  
  //11/12/2012:ABorsani:aggiunta variabile
  private static Integer TOT_MAT_UPS = 19;

  // Posizione Preventivo, non inizia con '#'
  private static Integer COD_ART = 0;
  private static Integer DESCR_ART = 1;
  private static Integer PREZZO_LORDO_UNIT = 2;
  private static Integer SCONTO_1 = 3;
  private static Integer SCONTO_2 = 4;
  private static Integer SCONTO_3 = 5;
  private static Integer AUMENTO = 6;
  private static Integer PREZZO_NETTO_UNIT = 7;
  private static Integer QUANT = 8;
  private static Integer UNIT_MISURA = 9;

  // formato: indica le righe che rappresentato la testata del preventivo
  private static String FORMATO = '#';
    
  // Costruttore
  public Preventivo_Carica(ApexPages.StandardController controller) {
    // richiamo il costruttore della classe base Page_Carica
    super( controller,
           Z_Preventivo_Testata__c.sObjectType,
           'Selezionare il file testo estratto dal sistema Tipre per il caricamento del/i preventivo/i.'
         );

    // map che contiene i vari record dei preventivi testata da inserire/aggiornare
    this.map_testata = new Map<String, Z_Preventivo_Testata__c>();       
  }
    
  // ritorna le varie testata dei preventivi inseriti/aggiornati
  public List<Z_Preventivo_Testata__c> getRecords() {
    return ( List<Z_Preventivo_Testata__c> ) this.map_testata.values(); 
  }
    
  // per inserire/aggiornare i vari preventivi presenti nel file da caricare
  // visualizza una schermata di conferma aggiornamento se esistono preventivi 
  // da aggiornare
  public PageReference save() {
        
    // controlla che il file da caricare abbia il formato corretto
    // metodo definito in Page_Carica
    if ( this.checkDocument(FORMATO, DOCFORMAT.WITHOUT_HEADER) ) {

      // set che contiene tutti i nomi (COD_PREV)
      // dei preventivi presenti nel file da caricare
      Set<String> set_prev_name = new Set<String>();              

      // carico i vari nome dei preventivi presenti
      // nel file nel set set_prev_name
      this.righe.reset();
      while ( this.righe.hasNext() ) {
        String[] riga = ( (String) this.righe.getNext() ).split(this.separator);
        if ( riga.get(0) == FORMATO && riga.size() > COD_PREV ) set_prev_name.add( riga[COD_PREV] );
      }
        
      // controllo se esistono a sistema preventivi
      // con nomi uguali a quelli presenti nel file (caricati in set_prev_name)    
      //11/12/2012:ABorsani: aggiunto campo Z_Tot_UPS__c                            
      for (Z_Preventivo_Testata__c pt : [ select Z_Val_Listino__c, Z_Tot_Zucchini__c, Z_Tot_QMC__c,
                                                 Z_Tot_Ortronics__c, Z_Tot_Legrand__c,
                                                 Z_Tot_Cablofil__c, Z_Tot_BTicino__c,
                                                 Z_Rag_Soc_Tipre__c, Z_Note__c, Z_Man_Ore__c,
                                                 Z_Man_Minuti__c, Z_Man_Costo__c, Z_Flag_QMC__c,
                                                 Z_Descr_Prev__c, Z_Descr_Listino__c, Z_Data_Prev__c,
                                                 Z_Cod_FTC__c, Z_Cod_Cliente__c, Z_Account__c,
                                                 OwnerId, Name, LastModifiedDate, Id, CreatedDate,
                                                 Z_Tot_UPS__c,
                                                 ( select Z_Unit_Misura__c, Z_Sconto_3__c,
                                                          Z_Sconto_2__c, Z_Sconto_1__c, Z_Quantit__c,
                                                          Z_Prodotto__c, Z_Prezzo_Netto_Unit__c, 
                                                          Z_Prezzo_Lordo_Unit__c,
                                                          Z_Preventivo_Testata__c, Z_Descr_Art__c, 
                                                          Z_Cod_Art__c, Z_Aumento__c, Name, Id
                                                          from Z_Preventivo_Posizione__r )
                                          from Z_Preventivo_Testata__c
                                          where Name in :set_prev_name ] ) {
        this.map_testata.put(pt.Name, pt);
      }
        
      // se sono presenti a sistema preventivi da aggiornare
      // visualizzo un messaggio a video per confermare l'aggiornamento
      if (!this.map_testata.isEmpty()) {
      	
        this.current_state = State.ConfirmSave;
        this.showWarningMessage('Aggiornare i seguenti preventivi?');
        return null;
      } else {

        // se non sono presenti preventivi da aggiornare
        // è possibile procedere con l'inserimento dei nuovi preventivi
        return this.completeSave();
      }         
    } else {

      // se il formato non è corretto ritorno
      // alla pagina iniziale di caricamento
      this.reset();
      return null;
    }
  }
    
  // esegue il vero e proprio salvataggio dei preventivi
  // viene lanciato direttamente dal metodo save se non sono
  // preventivi da aggiornare
  // se sono presenti preventivi da aggiornare viene lanciato tramite
  // il pulsante a video per la conferma dell'inserimento/aggiornamento
  // dei preventivi
  public PageReference completeSave() {
       
    // cambio lo stato
    this.current_state = State.Results;
    
    Savepoint sp;

    try {
      sp = Database.setSavepoint();
      
      // lista di tutti i preventivi posizione
      // vedere ExtendedList per il costruttore
      ExtendedList list_posizione = new ExtendedList( new List< List<Z_Preventivo_Posizione__c> >(),
                                                      new List<Z_Preventivo_Posizione__c>() );
      
      // inserisco in map_user tutti gli FTC
      Map<String, ID> map_user = new Map<String, ID>();            
      for (User u: [ select Id, Z_Cod_FTC_RM__c
                     from User
                     where UserRole.Name LIKE 'FTC%' ] ) {
        map_user.put(u.Z_Cod_FTC_RM__c, u.Id);
      }
      
      // lista estesa dei nomi dei prodotti (COD_ART)
      // usando liste di set posso inserire più di 1000 elementi
      List<Set<String>> set_prod_name = new List< Set<String> >();
      // inizializzo la lista con il primo set vuoto
      // in modo sia possibile inserire 
      set_prod_name.add(new Set<String>());
      
      // set dei nomi degli account, massimo 1000 clienti che equivalgono a massimo
      // 1000 preventivi per file, accettabile
      Set<String> set_account_name = new Set<String>();
      
      // scansiono le varie righe del documento
      this.righe.reset();
      while (this.righe.hasNext()) {
        
        // vettore che rappresenta la riga del file caricato
        String[] riga = this.righe.getNext().split( this.separator, ExtendedList.LIST_LIMIT );
        integer rigaSize = riga.size();
        
        // se è una testata del preventivo
        // se il campo ID_CLIENTE_SFDC è valorizzato nel file
        // se il numero di clienti presenti in set_account_name è < 1000
        if (rigaSize > ID_CLIENTE_SFDC
            && riga.get(0) == FORMATO
            && set_account_name.size() < 1000) {
                
          set_account_name.add(riga[ID_CLIENTE_SFDC]);
          
        } else if (rigaSize > COD_ART
                   && riga.get(0) != FORMATO
                   && set_prod_name.size() < 7) {
          // se è una posizione del preventivo
          // se il COD ART è valorizzato e se il numero totale dei prodotti
          // presenti nel documento è < 6000                    

          // prelevo l'ultimo set della lista dei prodotti
          Set<String> last = set_prod_name.get(set_prod_name.size() - 1);
          
          // se questo set ha meno di 1000 elementi è possibile
          // inserire un nuovo elemento
          if (last.size() < 1000) 
            last.add(riga[COD_ART]);
          else {
          	
            // aggiungi un nuovo set alla lista e inserisco il prodotto
            Set<String> new_last = new Set<String>();
            set_prod_name.add(new_last);
            new_last.add(riga[COD_ART]);
          }
        }

      }
      
      // uso una mappa estesa per memorizzare tutti i prodotti associati alle
      // varie righe del preventivo
      // il mapping è tra lo Z_ID_Esterno e ID del prodotto
      ExtendedMap map_product = new ExtendedMap();
      for (Set<String> inner_set_prod_name : set_prod_name) {
        for (Product2 p: [ select Id, Z_ID_Esterno__c
                           from Product2
                           where Z_ID_Esterno__c in :inner_set_prod_name ] ) {
          if (p.Z_ID_Esterno__c != null)
            map_product.put(p.Z_ID_Esterno__c, p.Id);
        }
      }
      
      // mappa estesa in cui inserisco il mapping tra Z_IDCliente__c è l'ID dei vari clienti
      // caricati prima in set_account_name
      ExtendedMap map_account = new ExtendedMap();            
      for (Account a: [ select Id, Z_IDCliente__c
                        from Account
                        where Z_IDCliente__c in :set_account_name ] ) {
        map_account.put(a.Z_IDCliente__c, a.Id);
      }
      
      // istanza della testata del preventivo
      Z_Preventivo_Testata__c pt;
      
      // per indicare se la riga corrente
      // è una testata oppure no
      boolean is_testata = false;

      // rivisito tutto il file caricato riga per riga
      this.righe.reset();            
      while ( this.righe.hasNext() ) {
        
        // vettore contenente i vari elementi della riga separati dal carattere this.separator
        // per il caricamento dei preventivi il carattere separatore è '|'    
        String[] riga = this.righe.getNext().split( this.separator, ExtendedList.LIST_LIMIT );
      	integer rigaSize = riga.size();
      	
        system.debug('$$$ riga: ' + riga + ' - size: ' + rigaSize );
                                   
        try {
          
          // Testata
          if (riga[0] == FORMATO) {
          
            // se la riga precedente era una testata allora
            // è necessario rimuovere il preventivo della riga precendente
            // in quanto non contiene prodotti
            if (is_testata  == true
                && pt != null)
              this.map_testata.remove(pt.Name);
              
            // imposto il flag per indicare che la riga corrente è
            // una testata del preventivo
            is_testata = true;
            
            // ricavo il preventivo da quelli presenti a sistema in base
            // al codice del preventivo
            pt = (Z_Preventivo_Testata__c) this.map_testata.get( riga[COD_PREV] );
                         
            // se il preventivo non è esiste a sistema
            if (pt == null) {
              // creo un nuovo preventivo
              pt = new Z_Preventivo_Testata__c( Name = riga[COD_PREV] );
              
              // valorizzo il titolare
              // se il CODICE FTC non è associato a nessun utente
              // il titolare diventa l'utente corrente
              if (map_user.get( riga[COD_FTC] ) != null)
                pt.OwnerId = map_user.get( riga[COD_FTC] ); 
                            
              // valorizzo la Data del preventivo              
              pt.Z_Data_Prev__c = DateUtilities.getDate( riga[DATA_PREV] );
            
              // inserisco il preventivo creato nella mappa delle testate                
              this.map_testata.put(pt.Name, pt);
            }
                         
            // valorizzo i vari campi - CODICE FTC
            if ( pt.Z_Cod_FTC__c != riga[COD_FTC] )
              pt.Z_Cod_FTC__c = riga[COD_FTC];
            
            // valorizzo i vari campi - ID CLIENTE SFDC (Z_ID_CLIENTE di Account)  
            if ( pt.Z_Cod_Cliente__c  != riga[ID_CLIENTE_SFDC] )
              pt.Z_Cod_Cliente__c   = riga[ID_CLIENTE_SFDC];
              
            // valorizzo i vari campi - ACCOUNT tramite map_account
            if (pt.Z_Account__c == null)
              pt.Z_Account__c = map_account.get( riga[ID_CLIENTE_SFDC] );

            // valorizzo i vari campi - Ragione Sociale prevente in Tipre
            if ( pt.Z_Rag_Soc_Tipre__c != riga[RAG_SOC_CLIENTE_TIPRE] )
              pt.Z_Rag_Soc_Tipre__c = riga[RAG_SOC_CLIENTE_TIPRE];
            
            rigaSize = riga.size();
            
            // valorizzo i vari campi - Descrizione Preventivo
            if ( rigaSize > DESCR_PREV
                 && pt.Z_Descr_Prev__c != riga[DESCR_PREV] )
              pt.Z_Descr_Prev__c = riga[DESCR_PREV];
            
            // valorizzo i vari campi - Descrizione Listino
            if ( rigaSize > DESCR_LIST
                 && pt.Z_Descr_Listino__c != riga[DESCR_LIST] )
              pt.Z_Descr_Listino__c = riga[DESCR_LIST];
            
            // valorizzo i vari campi - Valore Listino
            if ( rigaSize > VAL_LIST
                 && pt.Z_Val_Listino__c != riga[VAL_LIST] )
              pt.Z_Val_Listino__c = riga[VAL_LIST];
            
            // valorizzo i vari campi - Note Preventivo
            if ( rigaSize > NOTE_PREV
                 && pt.Z_Note__c != riga[NOTE_PREV] )
              pt.Z_Note__c = riga[NOTE_PREV];

            // valorizzo i vari campi - Totale BT
            if ( rigaSize > TOT_BT
                 && String.valueOf(pt.Z_Tot_BTicino__c ) != riga[TOT_BT] )
              pt.Z_Tot_BTicino__c = DecimalUtilities.getFromVector(riga, TOT_BT, pt.Z_Tot_BTicino__c);
            
            // valorizzo i vari campi - Totale LG
            if ( rigaSize > TOT_LG
                 && String.valueOf(pt.Z_Tot_Legrand__c) != riga[TOT_LG] )
              pt.Z_Tot_Legrand__c = DecimalUtilities.getFromVector(riga, TOT_LG, pt.Z_Tot_Legrand__c);
            
            // valorizzo i vari campi - Totale ZUC
            if ( rigaSize > TOT_ZUC
                 && String.valueOf(pt.Z_Tot_Zucchini__c) != riga[TOT_ZUC] )
              pt.Z_Tot_Zucchini__c = DecimalUtilities.getFromVector(riga, TOT_ZUC, pt.Z_Tot_Zucchini__c);
            
            // valorizzo i vari campi - Totale CABLOFIL
            if ( rigaSize > TOT_CABLOFIL
                 && String.valueOf(pt.Z_Tot_Cablofil__c) != riga[TOT_CABLOFIL] )
              pt.Z_Tot_Cablofil__c  = DecimalUtilities.getFromVector(riga, TOT_CABLOFIL, pt.Z_Tot_Cablofil__c);
            
            // valorizzo i vari campi - Totale Ortronics
            if ( rigaSize > TOT_ORTRONICS
                 && String.valueOf(pt.Z_Tot_Ortronics__c) != riga[TOT_ORTRONICS] )
              pt.Z_Tot_Ortronics__c = DecimalUtilities.getFromVector(riga, TOT_ORTRONICS, pt.Z_Tot_Ortronics__c);
            
            // valorizzo i vari campi - Totale Costo Manodopera
            if ( rigaSize > MAN_COSTO
                 && String.valueOf(pt.Z_Man_Costo__c) != riga[MAN_COSTO] )
              pt.Z_Man_Costo__c     = DecimalUtilities.getFromVector(riga, MAN_COSTO, pt.Z_Man_Costo__c);
            
            // valorizzo i vari campi - Totale Manodopera Minuti
            if ( rigaSize > MAN_MIN
                 && String.valueOf(pt.Z_Man_Minuti__c) != riga[MAN_MIN] ) 
              pt.Z_Man_Minuti__c = DecimalUtilities.getFromVector(riga, MAN_MIN, pt.Z_Man_Minuti__c);
            
            // valorizzo i vari campi - Totale Manodopera Ore
            if ( rigaSize > MAN_ORE
                 && String.valueOf(pt.Z_Man_Ore__c) != riga[MAN_ORE] ) 
              pt.Z_Man_Ore__c = DecimalUtilities.getFromVector(riga, MAN_ORE, pt.Z_Man_Ore__c);
             
            //11/12/2012:ABorsani: aggiunta istruzione
            if( rigaSize > TOT_MAT_UPS && String.valueOf(pt.Z_Tot_UPS__c) != riga[TOT_MAT_UPS])
            	pt.Z_Tot_UPS__c = DecimalUtilities.getFromVector(riga, TOT_MAT_UPS, pt.Z_Tot_UPS__c);
            else
            	pt.Z_Tot_UPS__c = 0;
            
            // valorizzo i vari campi - Totale QMC
            if (rigaSize > TOT_QMC
                && riga[TOT_QMC] != null) {
              
              // se il Totale QMC è diverso da 0 il Flag QMC è abilitato
              
              pt.Z_Flag_QMC__c = true; 
              
              if ( String.valueOf(pt.Z_Tot_QMC__c) != riga[TOT_QMC] )
                pt.Z_Tot_QMC__c = DecimalUtilities.getFromVector(riga, TOT_QMC, pt.Z_Tot_QMC__c);
              
              if (pt.Z_Tot_QMC__c == 0)
                pt.Z_Flag_QMC__c = false; 
           
            } else {
              pt.Z_Flag_QMC__C = false;
            }

          } else if (riga[0].length() <= 2) {
            // RIGA NON VALIDA, IGNORO
            continue;
          } else { // POSIZIONE
           
            // istanza della posizione del preventivo (prodotto)
            Z_Preventivo_Posizione__c pp;
           
            // siamo in posizione, imposto a false il flag per la testata             
            is_testata = false;

            // cerco il la riga del preventivo tra quelli presenti a sistema
            // se esiste valorizzo la variabile pp con questa riga preventivo
            for (Z_Preventivo_Posizione__c tmp_pp: pt.Z_Preventivo_Posizione__r) {
              if ( tmp_pp.Z_Cod_Art__c == riga[COD_ART] ) {
                pp = tmp_pp;
                break;
              }
            }
           
            // se non è ho trovato la posizione del preventivo             
            if (pp == null) {
              // creo una nuova posizione del preventivo
              pp = new Z_Preventivo_Posizione__c( Z_Preventivo_Testata__r = pt,
                                                  Z_Cod_Art__c = riga[COD_ART]
                                                );
            }
                        
            // valorizzo il prodotto
            if (pp.Z_Prodotto__c == null)
              pp.Z_Prodotto__c = map_product.get( riga[COD_ART] );
             
            rigaSize = riga.size();
            
            // valorizzo la descrizione dell'articolo           
            if ( rigaSize > DESCR_ART
                 && pp.Z_Descr_Art__c   != riga[DESCR_ART] )
              pp.Z_Descr_Art__c   = riga[DESCR_ART];
           
            // valorizzo l'unità di misura
            if ( rigaSize > UNIT_MISURA
                 && pp.Z_Unit_Misura__c != riga[UNIT_MISURA] )
              pp.Z_Unit_Misura__c = riga[UNIT_MISURA];

            // valorizzo il prezzo lordo unitario
            if (rigaSize > PREZZO_LORDO_UNIT)
              pp.Z_Prezzo_Lordo_Unit__c = DecimalUtilities.getFromVector(riga,
                                                                         PREZZO_LORDO_UNIT,
                                                                         pp.Z_Prezzo_Lordo_Unit__c);
           
            // valorizzo gli SCONTI (1)
            if (rigaSize > SCONTO_1)
              pp.Z_Sconto_1__c = DecimalUtilities.getFromVector(riga, SCONTO_1, pp.Z_Sconto_1__c);
           
            // valorizzo gli SCONTI (2)
            if (rigaSize > SCONTO_2)
              pp.Z_Sconto_2__c = DecimalUtilities.getFromVector(riga, SCONTO_2, pp.Z_Sconto_2__c);
           
            // valorizzo gli SCONTI (3)
            if (rigaSize > SCONTO_3)
              pp.Z_Sconto_3__c = DecimalUtilities.getFromVector(riga, SCONTO_3, pp.Z_Sconto_3__c);
           
            // valorizzo l'AUMENTO
            if (rigaSize > AUMENTO)
              pp.Z_Aumento__c = DecimalUtilities.getFromVector(riga, AUMENTO, pp.Z_Aumento__c);                   
           
            // valorizzo il prezzo netto unitario
            if (rigaSize > PREZZO_NETTO_UNIT)
              pp.Z_Prezzo_Netto_Unit__c = DecimalUtilities.getFromVector(riga,
                                                                         PREZZO_NETTO_UNIT,
                                                                         pp.Z_Prezzo_Netto_Unit__c);

            // valorizzo la quantità
            if (rigaSize > QUANT)
              pp.Z_Quantit__c = DecimalUtilities.getFromVector(riga,QUANT,pp.Z_Quantit__c);

            // aggiungo la posizione alla lista
            list_posizione.add(pp);
          }
                 
        } catch (Exception e) {
          this.showErrorMessage('Si è verificato un errore nel data-entry. Controllare i dati che siano corretti. ' + e);
          return null;
        }
      }
       
      // rimuovo l'ultima testata del preventivo se non ha prodotti    
      if (is_testata  == true
          && pt != null)
        this.map_testata.remove(pt.Name);

      // se ci sono testate del preventivo da inserire 
      if (this.map_testata.size() > 0 ) {
        
        // aggiorno/inserisco le varie testate
        upsert this.map_testata.values();

        // aggiorno il riferimento delle varie posizioni con le relative testate 
        list_posizione.reset();
        while (list_posizione.hasNext()) {
        
          // ricavo il preventivo dalla lista
          Z_Preventivo_Posizione__c pp = (Z_Preventivo_Posizione__c) list_posizione.getNext();
          
          // aggiorno il reference alla testat
          if (pp.Z_Preventivo_Testata__c == null)
          pp.Z_Preventivo_Testata__c = pp.Z_Preventivo_Testata__r.Id;
                           
        }

        // inserisco/aggiorno le varie posizioni dei preventivi
        list_posizione.doUpsert();
          
        // messaggio di info sui preventiv caricati
        this.showInfoMessage('Sono stati caricati i seguenti preventivi');
      } else {
        // se non ci sono preventivi ritorno alla pagina di caricamento
        this.showInfoMessage('Non è stato possibile caricare nessun preventivo.');
        this.current_state = State.Load;
      }

      return null;

    } catch (Exception e){
      if (sp != null) Database.rollback(sp);
      this.showErrorMessage(SystemMessage.getErrorString('Preventivo_Carica', e));
      return null;
    }
  }
}