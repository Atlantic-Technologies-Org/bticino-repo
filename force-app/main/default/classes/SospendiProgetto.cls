//
// 23/09/2016: RdellAcqua modifata per gestione richiesta 
// 			   data di sospensione se non presente direttamente nella pagina 
public class SospendiProgetto {

    public Z_Progetto__c        prog_Orig {get; set;}
    public boolean              noSospension {get; set;}
    public boolean              dateOverClose {get; set;}
    public boolean              isLavoro {get; set;}

    public SospendiProgetto (ApexPages.StandardController stdController) {
    
        // Recupero il progetto originale
        prog_Orig = [Select Id, Name, Z_Stato_dell_Opportunit__c, 
                            Z_Stato_di_Ripristino__c, Z_Sospesa_Fino_a__c, 
                            Z_Chiusura_Prevista_Progetto__c,
                            Z_Tipo_di_Opportunita__c 
                       from Z_Progetto__c 
                      where Id = :ApexPages.currentPage().getParameters().get('idProgetto')];
                       
        
        // Verifico l'inserimento della data di durata sospensione
        noDateSospension();
    }
    
    public PageReference noDateSospension() {
        noSospension = false;
        dateOverClose = false;
        isLavoro = prog_Orig.Z_Tipo_di_Opportunita__c <>  Util_LavoroCantiere.TIPO_OPPORTUNITA_CANTIERE;
        
        
        if( prog_Orig.Z_Sospesa_Fino_a__c == null 
        	|| prog_Orig.Z_Sospesa_Fino_a__c > prog_Orig.Z_Chiusura_Prevista_Progetto__c  ) {
            noSospension = true;
        } 
        
        return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+prog_Orig.Id);
        page.setRedirect(true);
        return page;    
    }
    
    public PageReference sospendi() {
    	system.debug('BOBH2O - IN METODO SOSPENDI');
        //if(!noSospension) {
        if(prog_Orig.Z_Sospesa_Fino_a__c != null) {
            
            system.debug('BOBH2O - IN METODO SOSPENDI DOPO if(prog_Orig.Z_Sospesa_Fino_a__c != null)');
            
            // Verifico eventuali incongruenze delle date
            if(prog_Orig.Z_Sospesa_Fino_a__c > prog_Orig.Z_Chiusura_Prevista_Progetto__c) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'ATTENZIONE: la data Sospesa Fino A non può essere successiva alla data di Chiusura Prevista!');
                ApexPages.addMessage(m);
                return null;           
            } else {
            	system.debug('BOBH2O - IN METODO SOSPENDI INPOSTAZIONE DATI ');
                prog_Orig.Z_Stato_di_Ripristino__c = prog_Orig.Z_Stato_dell_Opportunit__c;
                prog_Orig.Z_Stato_dell_Opportunit__c = Cost.PROGETTO_STATO_SOSPESA;
                
                try{
                	system.debug('BOBH2O - IN UPDATE PROGETTO');
                    update prog_Orig;
                }catch(Exception e) {
                    SystemMessage.controllerError('Sospendi Progetto', e); 
                    return null;
                }
                system.debug('BOBH2O - Ritorno alla pagina del progetto');
                SystemMessage.MessageConfirm('Salvataggio avvenuto con successo ');
                PageReference page = new PageReference('/'+prog_Orig.Id);
                page.setRedirect(true);
                return page;
            }
            
        } else {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Per Sospendere un Progetto è necessario inserire la data Sospesa fino a!');
            ApexPages.addMessage(m);
            return null;
        }
    }
    
    //
    // Salvataggio delle modifiche
    // public PageReference
    
    // public void save(){
    
	public PageReference save(){		
		return sospendi();
    }	
}