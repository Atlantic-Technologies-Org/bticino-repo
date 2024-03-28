/********************************
    Creata da: Ramona/Alberto
    Data: 8 aprile 2013
********************************/

/* Classe che gestisce la selezione delle Microsegnalazioni e la loro assegnazione alla SM chiamante */
public class SelezioneMicroSegn{

    public String                               idSM;
    public List<Z_Segnalazioni_Mercato__c>      lMicro {get; set;}
    public Z_Segnalazioni_Mercato__c            sm {get; set;}
    public Boolean                              isError {get; set;} 
    public Boolean                              existSM {get; set;}    
    
    public SelezioneMicroSegn() {    
        idSM = ApexPages.currentPage().getParameters().get('idSM');
        sm = New Z_Segnalazioni_Mercato__c();
        isError = false;  
        
        // Verifico che la SM sia nello stato PUBBLICATO
        Z_Segnalazioni_Mercato__c msm = [select Id, Z_MM_SM__c, Z_SM_Stato__c from Z_Segnalazioni_Mercato__c Where Id = :idSM];
        if(msm.Z_SM_Stato__c != Cost.SM_STATO_PUBBLICATO) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'ATTENZIONE: la segnalazione di mercato deve essere nello stato PUBBLICATO!');
            ApexPages.addMessage(m);
            existSM = true;
        }         
    }
    
    // Cerca le Microsegnalazioni che non sono associate a Segnalazioni e che abbiano lo stato CHIUSO,
    // non considerando quelle che sono state risolte direttamente
    public PageReference findMicro() {
        isError = false; 
        try {
            lMicro =  new List<Z_Segnalazioni_Mercato__c>();
            
            // Se specifico il prodotto
            if(sm.Z_SM_Desc_Prodotto__c!=null) {

                lMicro = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c
                          From Z_Segnalazioni_Mercato__c
                          Where Z_MM_AssSM__c = false and Z_SM_Stato__c IN (:Cost.SM_STATO_GESTIONE_STC, :Cost.SM_STATO_ASSEGN_STC) 
                          and Z_SM_Desc_Prodotto__c = :sm.Z_SM_Desc_Prodotto__c
                          and Z_MM_Soluz_Diretta__c = false]; 
            } else { 
            
                // Estraggo tutte le SM indipendentemente dal prodotto           
                lMicro = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c
                          From Z_Segnalazioni_Mercato__c 
                          Where Z_MM_AssSM__c = false and Z_SM_Stato__c IN (:Cost.SM_STATO_GESTIONE_STC, :Cost.SM_STATO_ASSEGN_STC) 
                          and Z_MM_Soluz_Diretta__c = false];             
            }
     
        } catch(Exception e) {
            return SystemMessage.controllerError('SelezioneMicroSegn', e);
        }
        return null;
    }

    // Salvo le MS selezionate assegnandole alla SM chiamante
    public PageReference saveMS() {

        // Verifico che sia stata selezionata almeno una microsegnalazione
        if(lMicro!= null) {
            Boolean found = false;            
            for(Z_Segnalazioni_Mercato__c sm: lMicro) {
                if(sm.Z_MM_AssSM__c) {
                    found = true;
                    break;
                }
            }
            if(!found) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare almeno una microsegnalazione!');
                ApexPages.addMessage(m);
                isError = true;
                return null;                
            } else {                          
                for(Z_Segnalazioni_Mercato__c sm: lMicro) {
                    if(sm.Z_MM_AssSM__c) {
                        sm.Z_MM_SM__c = idSM;
                        sm.Z_SM_Stato__c = Cost.SM_STATO_CHIUSO;    // CHIUDO la MM
                        //sm.OwnerId = sm.createdById;    // Riporto il titolare = chi l'ha creata
                        try { update sm; } catch(Exception e) {return SystemMessage.controllerError('SelezioneMicroSegn', e);}
                    }
                }
            }
        }
        findMicro();
        return null;
    }
        
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idSM);
        page.setRedirect(true);
        return page;
    } 

}