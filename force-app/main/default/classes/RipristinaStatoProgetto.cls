public class RipristinaStatoProgetto {

    public Z_Progetto__c        prog_Orig;

    public RipristinaStatoProgetto (ApexPages.StandardController stdController) {
    
        // Recupero il progetto originale
        prog_Orig = [Select Id, Name from Z_Progetto__c where Id = :ApexPages.currentPage().getParameters().get('idProgetto')];
    
    }
    
    public PageReference ripristina() {
    
        Z_Progetto__c prg = [Select Z_Stato_dell_Opportunit__c, Z_Stato_di_Ripristino__c from Z_Progetto__c where Id = :prog_Orig.Id];  
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_SOSPESA) {
        
            if(prg.Z_Stato_di_Ripristino__c == null || prg.Z_Stato_di_Ripristino__c == '' || prg.Z_Stato_di_Ripristino__c == Cost.PROGETTO_STATO_SOSPESA) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Impossibile ripristinare lo Stato precedente perché non memorizzato!');
                ApexPages.addMessage(m);
                return null;
            }
            
            // Riapro il progetto nello Stato di Ripristino memorizzato e annullo la data di sospensione
            prog_Orig.Z_Stato_dell_Opportunit__c = prg.Z_Stato_di_Ripristino__c;
            prog_Orig.Z_Stato_di_Ripristino__c = null;
            prog_Orig.Z_Sospesa_Fino_a__c = null;
            try{
                update prog_Orig;
            }catch(Exception e) {
                SystemMessage.controllerError('Ripristino Stato', e); 
                return null;
            }
            
            PageReference page = new PageReference('/'+prog_Orig.Id);
            page.setRedirect(true);
            return page;
        }
        
        return null;
          
    }
    
}