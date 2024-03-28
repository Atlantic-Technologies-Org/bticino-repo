// Alberto 30.11.2011
public class RifiutaBando {

    String                            idProgetto;
    public Z_Progetto__c              progetto{get; set;}  
    public boolean                    check { get; set; }
        
    public RifiutaBando() {
    
        try {
            idProgetto= ApexPages.currentPage().getParameters().get('idProgetto');
            progetto = [Select Id, Name, OwnerId, createdById, Z_ID_Opportunit__c, Z_Motivazione_Rifiuto_Bando__c, Z_Motivazione_Breve_Rifiuto_Bando__c from Z_Progetto__c Where Id=:idProgetto];    
        
            // Verifico la titolarità
            checkTitolarita();
                                                 
        } catch(Exception e)
        {
            SystemMessage.controllerError('RifiutaBando', e);
        }
    }

    // Solo l'utente titolare del Bando (o l'amministratore) può rifiutarlo, non l'utente KAP-SEG che lo ha creato né nessun altro ftc
    public boolean checkTitolarita() {
        check = true;    
        if(UserInfo.GetProfileId() != [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id) {
            if(UserInfo.GetUserRoleId() == [Select Id from UserRole where Name =: cost.RUOLO_SEG_PR].Id) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: non avete i privilegi per eseguire questa operazione!');
                ApexPages.addMessage(m);
                check = false;
                return false;
            }        
            if(progetto.OwnerId != UserInfo.GetUserId()) {
                ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: non avete i privilegi per eseguire questa operazione!');
                ApexPages.addMessage(m);
                check = false;
                return false;
            }        
        }
        return true;
    }


    public PageReference cancel() {    
               
        // Ritorno al Progetto  
        return new PageReference('/'+idProgetto); 
           
    }

    public PageReference Save() {
    
        // Se non si seleziona un motivo non si può rifiutare un Bando
        if(progetto.Z_Motivazione_Breve_Rifiuto_Bando__c == Null) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: è necessario selezionare un motivo per rifiutare il Bando!');
            ApexPages.addMessage(m); 
            return null;     
        } else {
            VariabiliStatiche.runRifiutaBando = true;  
            
            // Salvo i motivi del rifiuto
            update progetto; 
                        
            // Riassegno a Player l'utente KAP-SEG che ha creato il Bando
            String    titolare = progetto.OwnerId;
            try {        
                Z_Team_Azione__c ta = new Z_Team_Azione__c();
                ta.Z_Ruolo_Venditore__c = 'Player';
                ta.Z_Progetto__c = idProgetto;
                ta.Z_Utente__c = progetto.createdById;           
                insert ta;
            } catch(Exception e) {
                SystemMessage.controllerError('RifiutaBando - insert new Player: ', e);
            }

            // Invio Mail Mediante Regola di Flusso
                    
            // Ritorno al Progetto 
            return new PageReference('/'+idProgetto);        
        }                 
    }
    
}