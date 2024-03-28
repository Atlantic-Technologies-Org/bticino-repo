/* Classe che gestisce l'inserimento dei Dispositivi degli Impianti */
public class SelezionaDispositiviImpianti {

    public String        idImpianto;
    public String        tipoImp;
    public String        subTitle {get; set;}
    public Boolean       isError {get; set;}
    public List<Z_Elenco_Dispositivi_Impianti__c>    lDisp {get; set;}
    public List<Z_Dispositivi_Impianto__c>    lDispImp {get; set;}
    public List<CustomDisp>    customDisp {get; set;}
     
    public SelezionaDispositiviImpianti () {
    
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');
        tipoImp = ApexPages.currentPage().getParameters().get('tipoImp');
        subTitle = 'Elenco Dispositivi selezionabili per l\'impianto '+tipoImp;
        isError = false;
        startIns();
    }

    public PageReference startIns() {
    
        // Verifico che l'impianto contenga il Tipo MH o ST di cui si vuole inserire/modificare i Dispositivi
        Asset imp = [Select Z_Tipo_Impianto_Descr__c, Id From Asset Where Id = :idImpianto];
        if(!imp.Z_Tipo_Impianto_Descr__c.contains(tipoImp)) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile inserire Dispositivi '+tipoImp+' perché l\'impianto non è di quel Tipo!');
            ApexPages.addMessage(m);
            isError = true;
            return null;
        }
        
        // Solo utenti DSI e STC_ADM possono inserire/modificare le Dispositivi, oppure scendono da WS
        Profile p = [Select Name From Profile Where Id = :UserInfo.getProfileId()];        
        if(p.Name != Cost.Profile_Name_Amm && p.Name != 'Z_STC_ADM') {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non siete abilitati ad inserire Dispositivi '+tipoImp+'!');
            ApexPages.addMessage(m);
            isError = true;
            return null;
        }
    
        lDisp = [Select Id, Z_Tipo_Impianto__c, Z_Codice__c, Name From Z_Elenco_Dispositivi_Impianti__c Where Z_Tipo_Impianto__c = :tipoImp]; //, Z_Quantita_Variabile__c
        lDispImp = [Select Z_Dispositivo__c, Z_Tipo_Impianto__c, Z_Quantita__c, Z_Asset__c, Id From Z_Dispositivi_Impianto__c Where Z_Asset__c = :idImpianto]; 
        if(!lDisp.isEmpty()) {

            customDisp = New List<CustomDisp>(); 
            for(Z_Elenco_Dispositivi_Impianti__c d : lDisp) {
                Boolean found = false;
                Decimal qta = 0;
                for(Z_Dispositivi_Impianto__c di : lDispImp) {
                    if(d.Id == di.Z_Dispositivo__c) {
                        found = true;
                        qta = di.Z_Quantita__c;
                        break;
                    }
                }
                if(found) {
                    customDisp.add(new customDisp(true,d,qta));
                } else
                    customDisp.add(new customDisp(false,d,qta));
            }
        }
        return null;
    }
    
    public PageReference save() {
        if(customDisp!=null) {
            List<Z_Dispositivi_Impianto__c> lDispImp = new List<Z_Dispositivi_Impianto__c>();
            for(CustomDisp cd: customDisp) {
                if(cd.selezionato) {
                
                    // Verifico che i dispositivi 'selezionati' contengano qtà > 0
                    if(cd.quantita <= 0) {
                        /*if(!cd.disp.Z_Quantita_Variabile__c && cd.quantita == 0) {
                            cd.quantita = 1;  // Per i dispositivi a qtà fissa = 1 la forzo se non inserita
                        } else {*/
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'I Dispositivi selezionati devono avere quantità maggiore di 0!');
                            ApexPages.addMessage(m);
                            return null;
                        //}
                    }
                
                    // Controllo le quantità inseribili dei dispositivi 'selezionati'
                    /*if(tipoImp == 'MH') {
                        if(!cd.disp.Z_Quantita_Variabile__c && cd.quantita <> 1) {
                            cd.quantita = 1;
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Il Dispositivo '+ cd.disp.Z_Codice__c + ' selezionato può essere solamente 1!');
                            ApexPages.addMessage(m);
                            return null;
                        }
                    }*/
                
                    Z_Dispositivi_Impianto__c di = new Z_Dispositivi_Impianto__c();
                    di.Z_Tipo_Impianto__c = tipoImp;
                    di.Z_Dispositivo__c = cd.disp.Id;
                    di.Z_Asset__c = idImpianto;
                    di.Z_Quantita__c = cd.quantita;
                    lDispImp.add(di);

                }
            }
            
            // Cancello i dispositivi esistenti ed inserisco quelli nuovi
            List<Z_Dispositivi_Impianto__c> lDispImpOld = [Select Id From Z_Dispositivi_Impianto__c Where Z_Asset__c = :idImpianto and Z_Tipo_Impianto__c = :tipoImp];
            if(!lDispImpOld.isEmpty()) {
                delete lDispImpOld;
            }
            if(!lDispImp.isEmpty()) {
                try {
                    insert lDispImp;
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Dispositivi Impianto', e);
                }
            }
        }
        PageReference page = new PageReference('/'+idImpianto);
        page.setRedirect(true);
        return page; 
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idImpianto);
        page.setRedirect(true);
        return page;
    }
    
     public class CustomDisp {                                    
        public Boolean        selezionato {get; set;} 
        public Z_Elenco_Dispositivi_Impianti__c    disp {get; set;}  
        public Decimal        quantita {get; set;}                                       
        public CustomDisp (Boolean sel,Z_Elenco_Dispositivi_Impianti__c d,Decimal qta) {                                                      
            selezionato = sel;
            disp = d; 
            quantita = qta;            
        }        
    }
}