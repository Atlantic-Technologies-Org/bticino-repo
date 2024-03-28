// Alberto 14.11.2011
/* Classe che recupera le eventuali incongruenze presenti in Team Azione e Clienti Coinvolti.
 * - Team Azione: ricerca utenti Non Attivi e/o Dimissionari
 * - Clienti Coinvolti: ricerca Clienti con Titolari cambiati
 * CLASSE DI TEST: Test_Progetto_Classi
*/
public class IncongruenzeProgetti {

    String                                idProgetto;
    String                                venditoreAss;
    String                                titSpecificato;
    String                                titAttuale;
    public Boolean                        Owner{get;set;}
    public Z_Progetto__c                  progetto{get; set;} 
    public List<CustomIncongruenze>       customInc{get; set;}  
    
    public IncongruenzeProgetti (ApexPages.StandardController stdController) {
    
        try {               
            idProgetto = stdController.getId();
            if(progetto==null) {                
                progetto= [Select Id, Name, OwnerId from Z_Progetto__c Where Id=:idProgetto];            
            }                       
                
            customInc = New List <CustomIncongruenze>(); 
            
            Owner();
                   
        }catch(Exception e) {            
            SystemMessage.controllerError('IncongruenzeProgetti', e);        
        }
       
    }

    public class CustomIncongruenze {
        
        public boolean                   selezionato{get; set;} 
        public String                    elCorr{get; set;}        
        public Z_Team_Azione__c          tAz{get; set;}        
        public Z_Clienti_Coinvolti__c    clCoinv{get; set;}  
        public Z_Clienti_Coinvolti__c    titolareClCoinv{get; set;} 
        public String                    statoUtenteTAz{get; set;}
        public String                    vendAss{get; set;}
        public String                    titSpec{get; set;}
        public String                    titAtt{get; set;} 
        public Boolean                   checkVisible{get; set;}           
                   
        public CustomIncongruenze (boolean checkVis, String elC, boolean sel, Z_Team_Azione__c ta, Z_Clienti_Coinvolti__c cc, String titolareCc, String stato, String venditore, String titSpecificato, String titAttuale) {                    
            checkVisible = checkVis;
            elCorr = elC;
            selezionato = sel;
            tAz = ta;            
            clCoinv = cc;   
            titolareClCoinv = New Z_Clienti_Coinvolti__c(Z_Titolare_Cliente__c = titolareCc);  
            statoUtenteTAz = stato;  
            vendAss = venditore;  
            titSpec = titSpecificato;
            titAtt = titAttuale;         
        }    
                    
    }

    // Eliminazione pulsante di correzione nel caso di utente non titolare del progetto
    public void Owner() {
        PRG_RIS__c pris = PRG_RIS__c.getInstance();
                
        Boolean existInTA = Util_LavoroCantiere.CheckTeamAzione (progetto.Id, UserInfo.GetUserId() );
        // 13/09/2016 
        //Modifica Roberto per spostamento logica in Classe Util_lavoroCantiere
        //if(UserInfo.GetUserId() != progetto.OwnerId && UserInfo.GetFirstName() != pris.PRG_RIS_UTENTE_DSI__c) {
		if(!existInTA && UserInfo.GetFirstName() != pris.PRG_RIS_UTENTE_DSI__c && UserInfo.GetName() != pris.PRG_RIS_UTENTE_LIBE__c) {
            //if(UserInfo.GetName() != pris.PRG_RIS_UTENTE_LIBE__c) {
                Owner = false;
            //} else {
            //    Owner = true;
            //}
        } else {
            Owner = true;
        }
    }

    // Metodo per il recupero delle incongruenze
    public List<CustomIncongruenze> getIncongruenze() {
    
        try {
            // Recupero i dati da Team Azione
            List<Z_Team_Azione__c> lTAz = [Select Id, Z_Utente__c, Z_Ruolo_Venditore__c from Z_Team_Azione__c where Z_Progetto__c = :idProgetto];
            Set<Id> setUtenteTAz = New Set<Id>(); 
            for(Z_Team_Azione__c ta : lTAz) {
                setUtenteTAz.add(ta.Z_Utente__c);
            }

            Map<Id,User> mTAz = New Map<Id,User>([Select Id, IsActive, Z_Dimissionario__c from User where Id IN :setUtenteTAz]);           
            for(Z_Team_Azione__c ta : lTAz) {
                User u = mTaz.Get(ta.Z_Utente__c);
                if(u.IsActive == false || u.Z_Dimissionario__c == true) {
                    if(ta.Z_Utente__c!=null)
                        venditoreAss = [select Name from User where Id = :ta.Z_Utente__c].Name;
                    customInc.add(New CustomIncongruenze(false,'Team Azione',false,ta,New Z_Clienti_Coinvolti__c(),null,'Venditore Non Attivo o Dimissionario',venditoreAss,'',''));
                }
            }
            
            // Recupero i dati da Clienti Coinvolti escludendo quelli nulli
            List<Z_Clienti_Coinvolti__c> lCc = [Select Id, Z_Titolare_Cliente__c, Z_Utente__c, Z_Account__c, Z_Ruolo_Cliente__c, Z_Account__r.Name from Z_Clienti_Coinvolti__c where Z_Progetto__c = :idProgetto and Z_Account__c != null and Z_Utente__c != null];
            Set<Id> setAccountCc = New Set<Id>();
            Set<Id> setUserCc = New Set<Id>();
            for(Z_Clienti_Coinvolti__c cc : lCc) {
                setAccountCc.add(cc.Z_Account__c);
                setUserCc.add(cc.Z_Utente__c);
            }

            Map<Id,Account> mCc = New Map<Id,Account>([Select Id, OwnerId from Account where Id IN :setAccountCc]);
            for(Z_Clienti_Coinvolti__c cc : lCc) {
                Account acc = mCc.Get(cc.Z_Account__c);
                if(acc.OwnerId != cc.Z_Titolare_Cliente__c) {
                    system.debug('ALB - Titolare_Cliente: '+cc.Z_Titolare_Cliente__c);
                    if(cc.Z_Utente__c!=null)
                        venditoreAss = [select Name from User where Id = :cc.Z_Utente__c].Name;
                    if(cc.Z_Titolare_Cliente__c!=null)    
                        titSpecificato = [select Name from User where Id = :cc.Z_Titolare_Cliente__c].Name;
                    if(acc.OwnerId!=null)
                        titAttuale = [select Name from User where Id = :acc.OwnerId].Name;
                    customInc.add(New CustomIncongruenze(true,'Cliente Coinvolto',false,New Z_Team_Azione__c(),cc,acc.OwnerId,'Titolare Non Corretto',venditoreAss,titSpecificato,titAttuale));
                }
            }
            
            // Verifico che il venditore associato non sia dimissionario o non attivo
            Map<Id,User> mCda = New Map<Id,User>([Select Id, IsActive, Name, Z_Dimissionario__c from User where Id IN :setUserCc]);
            for(Z_Clienti_Coinvolti__c cc : lCc) {
                Account acc = mCc.Get(cc.Z_Account__c);
                User u = mCda.Get(cc.Z_Utente__c);
                if(u.IsActive == false || u.Z_Dimissionario__c == true) {
                    if(cc.Z_Utente__c!=null) {
                        venditoreAss = [select Name from User where Id = :cc.Z_Utente__c].Name;
                    }
                    customInc.add(New CustomIncongruenze(false,'Cliente Coinvolto',false,New Z_Team_Azione__c(),cc,acc.OwnerId,'Venditore Non Attivo o Dimissionario',venditoreAss,'',''));    
                }
            }
                
            return customInc;

        }catch(Exception e) {
            system.debug('ALB - customInc: '+customInc);
            SystemMessage.controllerError('getIncongruenze', e);
            return New List<CustomIncongruenze>();
        }
        return New List<CustomIncongruenze>();
    }

    // Metodo per correggere i titolari dei Clienti Coinvolti - solo il Titolare del PRG può farlo
    public PageReference correggiTitolare() { 
        system.debug('ALB correggiTitolare START');  
        try {
            if(customInc!=null) {
                for(CustomIncongruenze curr: customInc) {
                    if(curr.selezionato) {
                        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Titolare_Cliente__c, Z_Utente__c from Z_Clienti_Coinvolti__c 
                                                     where Z_Progetto__c = :idProgetto and Z_Account__c = :curr.clCoinv.Z_Account__c and
                                                     Z_Ruolo_Cliente__c = :curr.clCoinv.Z_Ruolo_Cliente__c limit 1];
                        cc.Z_Titolare_Cliente__c = curr.titolareClCoinv.Z_Titolare_Cliente__c;
                        update cc;
                    }
                }
            }
        }catch(Exception e) {
            SystemMessage.controllerError('correggiTitolare', e);
            return null;
        }
        system.debug('ALB correggiTitolare END');
        // Ricarico il Progetto        
        PageReference page = new PageReference('/'+idProgetto);                
        page.setRedirect(true);              
        return page;           
    } 

}