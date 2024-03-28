/* Classe per l'inserimento di una MicroSegnalazione partendo dal corrispondente 
   elenco correlato della Segnalazione padre mediante il pulsante Nuovo */
public class creaMicroSegn{

    public String                            idSM;
    public Z_Segnalazioni_Mercato__c         sm {get; set;}
    public Boolean                           isError {get; set;}   
    
    public creaMicroSegn() {    
        idSM = ApexPages.currentPage().getParameters().get('idSM');
        sm = New Z_Segnalazioni_Mercato__c();
        sm.Z_MM_SM__c = idSM;
        sm.Z_MM_Microsegnalazione__c = true;
        sm.Z_MM_AssSM__c = true;
        sm.Z_SM_Stato__c = 'Chiuso';
        sm.Z_SM_Desc_Prodotto__c = [Select Z_SM_Desc_Prodotto__c From Z_Segnalazioni_Mercato__c Where Id = :idSM].Z_SM_Desc_Prodotto__c;
        sm.Z_SM_Data_Pub__c = Date.Today();
        isError = false;  
    }

    // Salvo la MS
    public PageReference saveMS() {
    
        if(sm.Z_SM_TipoSegn__c == null) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare il Tipo Segnalazione!');
            ApexPages.addMessage(m);
            isError = true;
            return null; 
        }
        if(sm.Z_SM_DescrProb__c == null) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre inserire una Descrizione del Problema!');
            ApexPages.addMessage(m);
            isError = true;
            return null; 
        }
        try {
            insert sm;
        } catch (Exception e) {
            return SystemMessage.controllerError('creaMicroSegn', e);
        }
        PageReference page = new PageReference('/'+idSM);
        page.setRedirect(true);
        return page;
    }

    public PageReference cancel() {
        PageReference page = new PageReference('/'+idSM);
        page.setRedirect(true);
        return page;
    } 

}