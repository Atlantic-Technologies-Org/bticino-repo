/*
*  Autore:      Andrea Borsani
*  Data creazione: 17/01/2013
*  Descrizione:  Effettua la ricerca delle anagrafiche per il portale 
*          MyHome Web (MHWeb)
*  Modifica: Ramona 20/10/2014
*        Aggiunti i seguenti valori in output: Codice Esic, Stato MhWeb, ID SF Account, ID SF Contact
*    
*  Classe di test: Test_WebServices
**/
global class WS_AnagPortali_MHWeb_New {

    global class AnagRequest
    {
        webservice String CodServizio;
        webservice Integer CodPortale;
        
        public AnagRequest(String CodServizio, Integer CodPortale)
        {
            this.CodServizio= CodServizio;
            
            if(CodPortale!=null)
              this.CodPortale = CodPortale;
        }
    }
    
    global class Response
    {
        webservice Error err;
        webservice Anagrafica anag;
        
        public Response(Error err, Anagrafica anag)
        {
          this.err= err;
          this.anag= anag;
        }
    }

  global class Error{
    
    webservice String Code;
    webservice String description;
    
    public Error(integer code, String description)
    {
      this.code= String.valueOf(code);
      this.description= description;
    }
  }
  
  global class Anagrafica{
    
    webservice String CODICE_SERV_EROG;
    webservice String COD_SERVIZI;
    
    webservice String CATEGORIA_ID;
    webservice String CODIFICA;
    webservice String NOME_AZIENDA;
    webservice String PARTITA_IVA;
    webservice String NOME;
    webservice String COGNOME;
    webservice String TELEFONO;
    webservice String CELL;
    webservice String EMAIL;
    webservice String FAX;
    webservice String INDIRIZZO;
    
    webservice String COMUNE;
    webservice String COMUNE_ISTAT;
    webservice String PROVINCIA;
    webservice String CAP;
    webservice String NAZIONE;
    
    webservice DateTime DATA_UPDATE;
    
    webservice String COD_ESIC;
    webservice String STATO_MHWEB;
    webservice String SF_ACCOUNT;
    webservice String SF_CONTACT;
    webservice String SF_LEAD;
    
    
    
    public Anagrafica( String CODICE_SERV_EROG, String COD_SERVIZI, String CATEGORIA_ID,
               String CODIFICA, String NOME_AZIENDA, String PARTITA_IVA, String NOME, String COGNOME,
               String TELEFONO, String CELL, String EMAIL, String FAX, String INDIRIZZO,
               String COMUNE, STRING COMUNE_ISTAT, String PROVINCIA, String CAP, String NAZIONE,
               DateTime DATA_UPDATE, String COD_ESIC, String STATO_MHWEB, String SF_ACCOUNT, 
               String SF_CONTACT, String SF_LEAD
             ){

      this.CODICE_SERV_EROG = CODICE_SERV_EROG;
      this.COD_SERVIZI = COD_SERVIZI;
      
      this.CATEGORIA_ID   = CATEGORIA_ID;
      this.CODIFICA     = CODIFICA;
      this.NOME_AZIENDA   = NOME_AZIENDA;
      this.PARTITA_IVA    = PARTITA_IVA;
      this.NOME       = NOME;
      this.COGNOME     = COGNOME;
      this.TELEFONO     = TELEFONO;
      this.CELL       = CELL;
      this.EMAIL       = EMAIL;
      this.FAX       = FAX;
      this.INDIRIZZO     = INDIRIZZO;
      
      this.COMUNE     = COMUNE;
      this.COMUNE_ISTAT   = COMUNE_ISTAT;
      this.PROVINCIA     = PROVINCIA;
      this.CAP       = CAP;
      this.NAZIONE     = NAZIONE;
      this.DATA_UPDATE   = DATA_UPDATE;
      
      this.COD_ESIC = COD_ESIC;
      this.STATO_MHWEB = STATO_MHWEB;
      this.SF_ACCOUNT = SF_ACCOUNT;
      this.SF_CONTACT = SF_CONTACT;
      this.SF_LEAD = SF_LEAD;
      
    }
  }
  
    webservice static Response AnagraficaByCodServizio_new(AnagRequest ar)
    {
      Anagrafica anag=null;
      Error err=null;
      
      try{
      
        if(ar.CodPortale<>1 && ar.CodPortale<>2)
          err = new Error(5,'Codice Portale non previsto: '+ar.CodPortale);
        else
        {
          List<Account> listAcc= [Select id,Z_macrocategoria__c,Z_Classe_MyHome__c,Name,Phone,Z_Posta_Elettronica__c,
                           Fax,BillingStreet,BillingCity,BillingState,BillingPostalCode,BillingCountry,
                           LastModifiedDate,Z_Stato_Cliente__c,Z_Codice_Servizi__c, Z_Partita_IVA__c,
                           Z_Stato_MHWeb__c,
                           (Select Z_Codice_Cliente_Esic__c From Relazione_Codice_Bic_Codice_Esic__r)  
                      from Account 
                      where Z_Codice_Servizi__c=:ar.CodServizio];
          
            if(listAcc.isEmpty())
            {  //Non ho trovato account, verifico i contatti
              
              List<Contact> listCon=[Select id,Account.name,Account.Z_macrocategoria__c,Account.Z_Stato_Cliente__c,Z_Codice_Servizi_Contatto__c,
                          FirstName,LastName,Z_Telefono__c,Z_Cellulare__c,Z_Email__c,Z_Fax__c,LastModifiedDate,Z_Stato_Nominativo__c,
                          Account.Z_Partita_Iva__c, Account.BillingPostalCode, Account.BillingCity, MailingPostalCode, MailingCity
                          from Contact
                          where Z_Codice_Servizi_Contatto__c=:ar.CodServizio];
                          
              if(listCon.isEmpty())
              {  //Non ho trovato neanche un contatto, cerco sui lead
                
                List<Lead> listLead=[Select id,Z_macrocategoria__c,Z_Codice_Servizi__c,Company,
                          Z_Cellulare_Contatto__c,Z_Telefono_Contatto__c,Z_Email__c,Z_Fax_Contatto__c,Street,City,State,PostalCode,Country
                          ,LastModifiedDate, Z_Partita_IVA__c
                          from Lead
                          where Z_Codice_Servizi__c=:ar.CodServizio];
                
                if(listLead.isEmpty())
                  err= new Error(1,Cost.WS_Rec_Not_Found);
                else
                {  //L'interrogazione dovrebbe restituire al massimo un solo record
                  
                  Lead l= listLead.get(0);
                  
                  VariabiliStatiche.stopAccountDuplicateCheck = true;
                  if(ar.CodPortale==2)
                    update new Lead(Id= l.Id, Z_Last_WS_MHWeb__c = Datetime.now());
                  else
                    update new Lead(Id= l.Id, Z_Last_WS_CallDate__c = Datetime.now());
                  
                  String codiceIstat = retrieveCodiceISTAT(l.PostalCode, l.City);
                  
                  anag = new Anagrafica('',l.Z_Codice_Servizi__c,(l.Z_macrocategoria__c!=null && l.Z_macrocategoria__c.length()>=3)?
                              l.Z_macrocategoria__c.substring(0,3): l.Z_macrocategoria__c,
                              'TM',l.Company,l.Z_Partita_IVA__c, '','',l.Z_Telefono_Contatto__c,l.Z_Cellulare_Contatto__c,l.Z_Email__c,l.Z_Fax_Contatto__c,
                              l.Street,l.City,codiceIstat,l.State,l.PostalCode,l.Country,l.LastModifiedDate, '','','','', l.id);
                  
                  if(codiceIstat=='-1')
                    err = new Error(7,Cost.WS_MissingCodiceIstat);
                  else
                    err = (ar.CodPortale==2)? new Error(2,'Codice temporaneo'): new Error(0,Cost.WS_Valid_Code);
                     
                } //if(listLead.isEmpty())
              } //if(listCon.isEmpty())
              else
              {  //L'interrogazione dovrebbe restituire al massimo un solo record
                Contact con= listCon.get(0);
  
                String categoria = (con.Account.Z_Partita_Iva__c==Cost.Bticino_PIVA )?'DIP':con.Account.Z_macrocategoria__c;                

                if(con.Account.Z_Stato_Cliente__c == Cost.cliAttivo)
                {
                  //23/08/2011:ABorsani: il record dell'anagrafica deve essere restituito in ogni caso
                  err = (ar.CodPortale==2)? new Error(3,Cost.WS_NotMyHomeClub) : new Error(0,Cost.WS_Valid_Code);
                  
                    //29/08/2011:ABorsani: la data viene salvata nell'apposito oggetto
                    //24/04/2012:ABorsani: ripristino salvataggio data sul campo del contatto
                    VariabiliStatiche.stopAccountDuplicateCheck = true;
                    if(ar.CodPortale==2)
                      update new Contact(Id= con.Id, Z_Last_WS_MHWeb__c = Datetime.now());
                    else
                      update new Contact(Id= con.Id, Z_Last_WS_CallDate__c = Datetime.now());
                    
                    String codiceIstat = (con.MailingPostalCode!=null && con.MailingCity!=null)? 
                                  retrieveCodiceISTAT(con.MailingPostalCode, con.MailingCity): 
                                   retrieveCodiceISTAT(con.Account.BillingPostalCode, con.Account.BillingCity);
                    if(codiceIstat=='-1')
                      err = new Error(7,Cost.WS_MissingCodiceIstat);
                    
                    anag = new Anagrafica('',con.Z_Codice_Servizi_Contatto__c,categoria,'CD',
                            '',con.Account.Z_Partita_IVA__c, con.FirstName,con.LastName,con.Z_Telefono__c,con.Z_Cellulare__c,con.Z_Email__c,con.Z_Fax__c,
                            '','',codiceIstat,'','','',con.LastModifiedDate,'','',con.Account.ID,con.ID, '');
                      
                } //if(con.Account.Z_Stato_Cliente__c == Cost.cliAttivo)
                else
                  err = new Error(6,'Cliente del contatto non attivo');
              } //else di if(listCon.isEmpty())
            } //if(listAcc.isEmpty())
            else
            {  //L'interrogazione dovrebbe restituire al massimo un solo record
            //ho trovato un account
              Account acc= listAcc.get(0);
              
                            
              String codServErog = null;                    
              Set<String> setClassiMH = new Set<String>{'A','B','C'};
              codServErog = setClassiMH.contains(acc.Z_Classe_MyHome__c)? acc.Z_Classe_MyHome__c : null; 
                  
                  //Restituzione classe My Home in lettere
              //String codServErog = null;
              //if(acc.Z_Classe_MyHome__c=='A')
              //  codServErog = '12';
              //else if(acc.Z_Classe_MyHome__c=='B')
              //  codServErog = '14';
              //else if(acc.Z_Classe_MyHome__c=='C')
              //  codServErog = '13';
              
              //else D,E,F = null
              
              /*String CODICE_SERV_EROG, String COD_SERVIZI, String CATEGORIA_ID,
               String CODIFICA, String NOME_AZIENDA, String PARTITA_IVA, String NOME, String COGNOME,
               String TELEFONO, String CELL, String EMAIL, String FAX, String INDIRIZZO,
               String COMUNE, STRING COMUNE_ISTAT, String PROVINCIA, String CAP, String NAZIONE,DateTime DATA_UPDATE
          */          

              if(acc.Z_Stato_Cliente__c==Cost.cliAttivo){
                
                VariabiliStatiche.stopAccountDuplicateCheck = true;
                if(ar.CodPortale==2)
                  update new Account(Id= acc.Id, Z_Last_WS_MHWeb__c = Datetime.now());
                else
                  update new Account(Id= acc.Id, Z_Last_WS_CallDate__c = Datetime.now());
                
                if(ar.CodPortale==2)
                  //23/08/2011:ABorsani: il record dell'anagrafica deve essere restituito in ogni caso
                  err = codServErog==null?new Error(3,Cost.WS_NotMyHomeClub):new Error(0,Cost.WS_Valid_Code);
                else
                  err = new Error(0,Cost.WS_Valid_Code);  
                  
                String codiceIstat = retrieveCodiceISTAT(acc.BillingPostalCode, acc.BillingCity);
                if(codiceIstat=='-1')
                  err = new Error(7,Cost.WS_MissingCodiceIstat);
                
                //Ramona: recupero il Codice Esic legato a quell'account
                List<Z_Codice_Cliente_Bic_Esic__c> codEsic =  [Select Z_Codice_Cliente_Esic__c 
                                                            from Z_Codice_Cliente_Bic_Esic__c
                                                            where Id_Account__c =: acc.Id
                                                            and Z_Flag_Obsoleto_Esic__c = false];
                 
                String cEsic ='';
                
                if(!codEsic.isEmpty())
                {  
                    if(codEsic.Size() == 1){
                        //se ne contiene uno solo restituisco il codice altrimenti non faccio nulla
                        cEsic = codEsic[0].Z_Codice_Cliente_Esic__c;
                    }
                    
                }
                
                //controllo che sia null perché nel caso in cui lo è nell'XML riporta errore
                String statoMHW ;
                statoMHW = acc.Z_Stato_MHWeb__c == null?'':acc.Z_Stato_MHWeb__c ;                
                
                anag = new Anagrafica(codServErog,acc.Z_Codice_Servizi__c,acc.Z_macrocategoria__c,'CD',
                          acc.Name,acc.Z_Partita_IVA__c,'','',acc.phone,'',acc.Z_Posta_Elettronica__c,acc.Fax,
                          acc.BillingStreet,acc.BillingCity,codiceIstat,acc.BillingState,acc.BillingPostalCode,
                          acc.BillingCountry,acc.LastModifiedDate,cEsic,statoMHW,acc.id, '', '' );    
              } //if(acc.Z_Stato_Cliente__c==Cost.cliAttivo)
              else
                err = new Error(6,Cost.WS_Account_NotActive);
                
            
             
                
            } //else di if(listAcc.isEmpty())
       } //if(ar.CodPortale<>1 && ar.CodPortale<>2)          
      }
      catch(Exception e){
        
        err= new Error(-1,Cost.WS_Error_DB+' '+e);
      }
      
        return new Response(err,anag);
    }
    
    //Recupera il codice ISTAT del comune
  static String retrieveCodiceISTAT(String cap, String localita){
    
    String istat;
    
    List<Z_CAP__c> listCAP = [select Z_Polo_Consumo__c 
                  from Z_CAP__c 
                  where name= :cap and Z_Localit__c= :localita limit 1];
                  
    if(!listCAP.isEmpty())
      istat = listCAP[0].Z_Polo_Consumo__c;
    else
      istat='-1';
      
    system.debug('$$$ istat '+istat+ ' - cap '+cap+' - localita '+localita);
    return istat;
  }
}