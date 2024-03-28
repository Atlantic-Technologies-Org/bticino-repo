/********************************
    Creata da: Alberto
    Data: 20 giugno 2013
********************************/

/* Classe che gestisce la selezione della Segnalazione di Mercato associabile alla MM chiamante */
public class SelezioneMacroSegn{

    public String                               idMM;
    public List<Z_Segnalazioni_Mercato__c>      lSegn {get; set;}
    public List<Z_Segnalazioni_Mercato__c>      lMS {get; set;}
    public List<Z_Segnalazioni_Mercato__c>      lMS2 {get; set;}
    public Z_Segnalazioni_Mercato__c            mm {get; set;}
    public Boolean                              isError {get; set;}
    public Boolean                              existSM {get; set;}   
    
    public SelezioneMacroSegn() {    
        idMM = ApexPages.currentPage().getParameters().get('idMM');
        mm = New Z_Segnalazioni_Mercato__c();
        isError = false;  
        
        // Verifico che la MM non sia già associata ad una SM
        lMS = New List<Z_Segnalazioni_Mercato__c>();
        lMS = [Select id, Name, Z_MM_AssSM__c, Z_MM_SM__c, Z_MM_SM__r.Name 
               From Z_Segnalazioni_Mercato__c 
               Where Z_MM_AssSM__c = true and id = :idMM];
        if(!lMS.IsEmpty()) {
            for(Z_Segnalazioni_Mercato__c sm : lMS) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'ATTENZIONE: la microsegnalazione risulta già associata alla Segnalazione di Mercato: '+sm.Z_MM_SM__r.Name+'!');
                ApexPages.addMessage(m);
                existSM = true;
            }
        }
        
        // Verifico che la MM sia nello stato PUBBLICATO o ASSEGNATA STC
        lMS2 = New List<Z_Segnalazioni_Mercato__c>();
        lMS2 = [Select id, Name, Z_MM_AssSM__c, Z_MM_SM__c, Z_MM_SM__r.Name 
               From Z_Segnalazioni_Mercato__c 
               Where Z_SM_Stato__c NOT IN (:Cost.SM_STATO_ASSEGN_STC,:Cost.SM_STATO_GESTIONE_STC) and id = :idMM];
        if(!lMS2.IsEmpty()) {
            for(Z_Segnalazioni_Mercato__c sm : lMS2) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'ATTENZIONE: la microsegnalazione deve essere nello stato IN GESTIONE STC o ASSEGNATA STC!');
                ApexPages.addMessage(m);
                existSM = true;
            }
        }
    }

    // Cerca le Segnalazioni di Mercato che non sono associate a MicroSegnalazioni e che abbiano lo stato PUBBLICATO
    public PageReference findSegn() {
        isError = false; 
        
         try {
            lSegn =  new List<Z_Segnalazioni_Mercato__c>();
            
            // Se specifico il prodotto
            if(mm.Z_SM_Desc_Prodotto__c!=null && (mm.Name=='' || mm.Name==null)) {

                lSegn = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c, Z_SM_AssMM__c
                          From Z_Segnalazioni_Mercato__c
                          Where Z_SM_Stato__c = :Cost.SM_STATO_PUBBLICATO and Z_SM_Desc_Prodotto__c = :mm.Z_SM_Desc_Prodotto__c]; 
                          
            } else if(mm.Z_SM_Desc_Prodotto__c==null && (mm.Name!='' &&  mm.Name!=null)) { 
                
                String nomeSegn = '%'+mm.Name+'%';
                lSegn = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c, Z_SM_AssMM__c
                          From Z_Segnalazioni_Mercato__c 
                          Where Z_SM_Stato__c = :Cost.SM_STATO_PUBBLICATO and Name like :nomeSegn];  
                
                system.debug('ALB nomeSegn: '+nomeSegn+' - Cost.SM_STATO_PUBBLICATO: '+Cost.SM_STATO_PUBBLICATO+' - lSegn: '+lSegn);
                                     
            } else if(mm.Z_SM_Desc_Prodotto__c!=null && (mm.Name!='' &&  mm.Name!=null)) {
            
                String nomeSegn = '%'+mm.Name+'%';
                lSegn = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c, Z_SM_AssMM__c
                          From Z_Segnalazioni_Mercato__c 
                          Where Z_SM_Stato__c = :Cost.SM_STATO_PUBBLICATO and Z_SM_Desc_Prodotto__c = :mm.Z_SM_Desc_Prodotto__c and Name like :nomeSegn];
                          
            } else if(mm.Z_SM_Desc_Prodotto__c==null && (mm.Name=='' || mm.Name==null)) {
            
                lSegn = [Select id, Name, Z_MM_AssSM__c, Z_SM_CodProd__c, Z_SM_Desc_Prodotto__c, Z_SM_Desc_Prodotto__r.Name,
                          Z_SM_Desc_Prodotto__r.ProductCode, Z_SM_Stato__c, Z_SM_DescrProb__c, Z_SM_AssMM__c
                          From Z_Segnalazioni_Mercato__c 
                          Where Z_SM_Stato__c = :Cost.SM_STATO_PUBBLICATO];
                          
            }
     
        } catch(Exception e) {
            return SystemMessage.controllerError('SelezioneMacroSegn', e);
        }
        
        return null;
    }
    
    // Salvo la Segnalazione di Mercato selezionata assegnandole la MM chiamante
    public PageReference saveSegn() {
        
        // Verifico che sia stata selezionata solo una segnalazione di mercato
        if(!lSegn.isEmpty()) {
            Integer cont = 0;
            for(Z_Segnalazioni_Mercato__c sm: lSegn) {
            system.debug('BOB - lSegn: '+lSegn);
                if(sm.Z_SM_AssMM__c) {
                    cont++;
                }
            }            
            if(cont>1) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare solo una segnalazione di mercato!');
                ApexPages.addMessage(m);
                isError = true;
                return null;                
            } else if(cont==0) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare una segnalazione di mercato!');
                ApexPages.addMessage(m);
                isError = true;
                return null; 
            } else if(cont==1) { 
                String IdSM;                      
                for(Z_Segnalazioni_Mercato__c sm: lSegn) {
                    if(sm.Z_SM_AssMM__c) {
                        IdSM = sm.Id;
                    }
                }
                if(IdSM!=null) {
                    
                    // Sulla MM associo la SM selezionata, alzo il flag corrispondente e CHIUDO la MM
                    Z_Segnalazioni_Mercato__c msm = [select Id, Z_MM_SM__c from Z_Segnalazioni_Mercato__c Where Id = :idMM];
                    msm.Z_MM_SM__c = IdSM;
                    msm.Z_MM_AssSM__c = true;
                    msm.Z_SM_Stato__c = Cost.SM_STATO_CHIUSO;     // CHIUDO la MM
                    //msm.OwnerId = msm.createdById;    // Riporto il titolare = chi l'ha creata
                    try {
                        update msm;
                    } catch(Exception e) {
                        return SystemMessage.controllerError('SelezioneMacroSegn', e);
                    }
                    
                    PageReference page = new PageReference('/'+idMM);
                    page.setRedirect(true);
                    return page;                 
                }
            }
        }
        return null;                      
    }   
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idMM);
        page.setRedirect(true);
        return page;
    }
    
}