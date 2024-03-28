/**
*  Autore:      Ramona Tocchella    
*  Data creazione: 18/09/2014
*  Descrizione:  Restituisce i dati di anagrafica di un contatto.
*  In input viene passato il Codice Contatto SF
*
*	Modifica: 19/06/2018 - Ramona Tocchella
*	Cambiata la macrocategoria da Z_Macrocategoria__C a Z_MacroCat__c
*	Inserito il campo Account.Z_Stato_MHPro__c come output per gestire sul sito MyBT gli stati Gold, Silver, Bronze
*	dei clienti MHPro dopo lo spegnimento del portale del 30 giugno 2018
*   
*	Classe di test: Test_WS_MHPRO
**/
global class WS_Anag_AppMHPro {

    webservice static List<Anagrafica> SearchAnag(List<String> listRecId, String idPortal){
    List<Anagrafica> listAnag = new List<Anagrafica>();
    
    try{
      //Controllo che la lista non sia vuota
      if(listRecId==null || listRecId.isEmpty()){
                    //Messaggio di errore        
                    Anagrafica ag = new Anagrafica();
                    setError(ag,'-1','Nessun dato di input');
                    listAnag.add(ag);}
      else{
        
        System.debug ('****************else listRecId ' + listRecId); 
        Set<String> setConId = new Set<String>();  
        sObject sObj;
        
        for(String rec: listRecId){
          
          Id tmpId;
          
          try{
            
            tmpId = (Id) rec;
          
          }catch(Exception e){
            
            Anagrafica ag = new Anagrafica();
            setError(ag,'9','ID SF non valido');
            ag.recId = rec;
            listAnag.add(ag);
            
            continue;
          }
            
          sObj = tmpId.getSObjectType().newSObject();
          
         if(sObj instanceof Contact)  //L'id fa riferimento ad un contatto
              {setConId.add(tmpId);
              System.debug ('****************if(sObj instanceof Contact) ');}
          else
         {
              //Tipo di dato non previsto
              Anagrafica ag = new Anagrafica();
              //ag.err = new Error(9,'ID SF non valido');
              setError(ag,'9','ID SF non valido');
              ag.recId = rec;
              listAnag.add(ag);
              
          }
          
        } //for(String rec:
        
        if(!setConId.isEmpty()){

          List<Contact> listCon = [select id, FirstName, LastName, Z_Cellulare__c,Z_Email__c,Z_Stato_Nominativo__c,Z_RichiestaCanc__c,
                          Account.id, Account.Name, Account.BillingStreet, Account.ADSF__HOUSENUMBER__C, Account.BillingCity, 
                          Account.BillingState,Account.BillingPostalCode, Account.BillingCountry, Account.Z_Partita_IVA__c, 
                          Account.Z_Liberatoria__c, Account.Z_Macrocat__c, Account.Owner.Name, Account.Owner.Email, 
                          Account.Z_Stato_Cliente__c, (Select Id From Portal_Users__r), Account.Z_Stato_MHWeb__c,Account.Z_Stato_MHPro__c,
                          Account.Z_Punteggio_MHPro__c, Account.Z_Punteggio__c
                      from Contact
                      where id in :setConId];
                      
           System.debug ('****************listCon ' + listCon);           
          //Salvataggio in struttura dati da restituire
          Contact con = listCon[0];
            
         // Per il contatto ricerco l'accesso al portale specifico.
         List<Z_Storico_Accessi_Portale__c> lsStPort = [Select Z_Regolamento__c
                                                         From Z_Storico_Accessi_Portale__c 
                                                        where Z_portale_web__c = :idPortal
                                                          and Z_UtentePortale__c = :con.Portal_Users__r[0].id];
         Anagrafica ag = new Anagrafica();
            
        populateContact(ag,con, !lsStPort.isEmpty()?lsStPort[0]:new Z_Storico_Accessi_Portale__c() );
        listAnag.add(ag);
        setConId.remove(con.Id);
      
          //Verifico la presenza di record non più esistenti/cancellati
          detectMissingRecords(listAnag, setConId);
        } //if(!setConId.isEmpty())

      }//else if(listRecId==null ||
    
    } //try
    
    catch(Exception e){
      
      listAnag.clear();
      Anagrafica ag = new Anagrafica();
      setError(ag,'-1','Errore '+e.getMessage());
      listAnag.add(ag);
      System.debug ('****************catch '); 
    }
    
    return listAnag;
  }
  
  static void populateContact(Anagrafica ag, Contact con, Z_Storico_Accessi_Portale__c stp ){
    
    ag.recId = con.Id;
    
    if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
      
      if(!con.Z_RichiestaCanc__c){
        
        ag.ID_CON       = con.Id;
        ag.NOME_CON     = con.FirstName;
        ag.COGNOME_CON  = con.LastName;
        ag.EMAIL_CON    = con.Z_Email__c;          
        
        ag.ID_ACC        = con.Account.Id;
        ag.NOME_ACC      = con.Account.Name;
        ag.INDIRIZZO_ACC = con.Account.BillingStreet;
        ag.CIVICO_ACC    = con.Account.ADSF__HOUSENUMBER__C;
        ag.COMUNE_ACC    = con.Account.BillingCity;
        ag.PROVINCIA_ACC = con.Account.BillingState;
        ag.CAP_ACC       = con.Account.BillingPostalCode;
        
        ag.P_IVA = con.Account.Z_Partita_IVA__c;
        ag.FTC_TITOLARE = con.Account.Owner.Name;
        ag.FTC_MAIL = con.Account.Owner.Email;
        ag.MACROCAT = con.Account.Z_MacroCat__c;
        ag.LIBERATORIA = con.Account.Z_Liberatoria__c;
        ag.REGOLAMENTO = stp.Z_Regolamento__c;
        ag.STATO_MH_WEB = con.Account.Z_Stato_MHWeb__c;
        ag.STATO_MH_PRO = con.Account.Z_Stato_MHPro__c;
        ag.PUNT_MH_PRO = con.Account.Z_Punteggio_MHPro__c;
        ag.PUNT_MH_WEB = con.Account.Z_Punteggio__c;
                
        setError(ag,'0', Cost.WS_Valid_Code);
        
      }else
        setError(ag,'1', 'Richiesta cancellazione');
    }else
      setError(ag,'6','Contatto non attivo');
  
  }
  
  static void detectMissingRecords(List<Anagrafica> listAnag, Set<String> setRecId){
    
    system.debug('$$$ setRecId '+setRecId);
    for(String recId: setRecId){
            
      Anagrafica ag = new Anagrafica();
      setError(ag,'1',Cost.WS_Rec_Not_Found);
      ag.recId = recId;
      listAnag.add(ag);
    }
    
  }
  
  static void setError(Anagrafica ag, String code, String descr){
    
    ag.Code_error = code;
    ag.Desc_error = descr;
  }
  
  global class Anagrafica{

    webservice String  Code_error;
    webservice String  Desc_error;
    webservice String  RecId;

    webservice String ID_ACC;
    webservice String ID_CON;
    
    webservice String NOME_ACC;
    webservice String INDIRIZZO_ACC;
    webservice String CIVICO_ACC;
    webservice String COMUNE_ACC;
    webservice String PROVINCIA_ACC;
    webservice String CAP_ACC;
    
    webservice String P_IVA;
    webservice String FTC_TITOLARE;
    webservice String FTC_MAIL;
    webservice String MACROCAT;
    webservice Boolean LIBERATORIA;
    webservice String REGOLAMENTO;
    webservice String STATO_MH_WEB;
    webservice String STATO_MH_PRO;
    webservice Decimal PUNT_MH_PRO;
    webservice Decimal PUNT_MH_WEB;

    webservice String NOME_CON;
    webservice String COGNOME_CON;
    webservice String EMAIL_CON;

  }
}