/* Classe che gestisce l'inserimento delle Funzioni degli Impianti */
public class SelezionaFunzioneImpianti {

    public String        idImpianto;
    public String        tipoImp;
    public String        subTitle {get; set;}
    public Boolean       isError {get; set;}
    public List<Z_MH_Funzionalit__c>    lFunz {get; set;}
    public List<Z_MH_Funzioni_Impianti__c>    lFunzImp {get; set;}
    public List<CustomFunz>    customFunz {get; set;}
     
    public SelezionaFunzioneImpianti() {
    
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');
        tipoImp = ApexPages.currentPage().getParameters().get('tipoImp');
        subTitle = 'Elenco Funzioni selezionabili per l\'impianto '+tipoImp;
        isError = false;
        startIns();
    }

    public PageReference startIns() {
    	/* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        // Verifico che l'impianto contenga il Tipo MH o ST di cui si vuole inserire/modificare le Funzioni
        Asset imp = [Select Z_Tipo_Impianto_Descr__c, Id From Asset Where Id = :idImpianto];
        if(!imp.Z_Tipo_Impianto_Descr__c.contains(tipoImp)) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile inserire Funzioni '+tipoImp+' perché l\'impianto non è di quel Tipo!');
            ApexPages.addMessage(m);
            isError = true;
            return null;
        }
        FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
        // Solo utenti DSI e STC_ADM possono inserire/modificare le Funzioni, oppure scendono da WS
        Profile p = [Select Name From Profile Where Id = :UserInfo.getProfileId()];        
        if(p.Name != Cost.Profile_Name_Amm && p.Name != 'Z_STC_ADM') {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non siete abilitati ad inserire Funzioni '+tipoImp+'!');
            ApexPages.addMessage(m);
            isError = true;
            return null;
        }
    
        lFunz = [Select Id, Z_Tipo_Impianto__c, Z_Codice__c, Name From Z_MH_Funzionalit__c Where Z_Tipo_Impianto__c = :tipoImp];
        lFunzImp = [Select Z_Tipo_Impianto__c, Z_Funzione__c, Z_Asset__c, Id From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :idImpianto]; 
        if(!lFunz.isEmpty()) {

            customFunz = New List<customFunz>(); 
            for(Z_MH_Funzionalit__c f : lFunz) {
                Boolean found = false;
                for(Z_MH_Funzioni_Impianti__c fi : lFunzImp) {
                    if(f.Id == fi.Z_Funzione__c) {
                        found = true;
                        break;
                    }
                }
                if(found) {
                    customFunz.add(new customFunz(true,f));
                } else
                    customFunz.add(new customFunz(false,f));
            }
        }
        return null;
    }

    public PageReference save() {
    
        if(customFunz!=null) {
            List<Z_MH_Funzioni_Impianti__c> lFunzImp = new List<Z_MH_Funzioni_Impianti__c>();
            for(customFunz cf: customFunz) {
                if(cf.selezionato) {
                    Z_MH_Funzioni_Impianti__c fi = new Z_MH_Funzioni_Impianti__c();
                    fi.Z_Tipo_Impianto__c = tipoImp;
                    fi.Z_Funzione__c = cf.funz.Id;
                    fi.Z_Asset__c = idImpianto;
                    lFunzImp.add(fi);
                }
            }
            // Cancello le funzioni esistenti ed inserisco quelle nuove
            List<Z_MH_Funzioni_Impianti__c> lFunzImpOld = [Select Id From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :idImpianto and Z_Tipo_Impianto__c = :tipoImp];
            if(!lFunzImpOld.isEmpty()) {
                delete lFunzImpOld;
            }
            if(!lFunzImp.isEmpty()) {
                try {
                    insert lFunzImp;
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Funzioni Impianti', e);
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
    
    public class CustomFunz {                                    
        public Boolean        selezionato {get; set;} 
        public Z_MH_Funzionalit__c    funz {get; set;}                                        
        public CustomFunz (Boolean sel,Z_MH_Funzionalit__c f) {                                                      
            selezionato = sel;
            funz = f;             
        }        
    }
}