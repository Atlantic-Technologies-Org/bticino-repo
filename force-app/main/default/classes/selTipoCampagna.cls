/* Classe per la gestione della CREAZIONE delle CAMPAGNE
 *
 * REGOLE:
 * - AMM e DCI: tutte
 * - Tutor: solo CORSI DI FORMAZIONE
 * - FTC e Altri profili: nessuna
 */
public class selTipoCampagna {

    public String    infoMSG { get; set; }
    public String    info {get; set;}
    public Boolean   errSelect {get; set;}
    public String    creaCorsoFormazione {get; set;}
    public String    creaCampagna {get; set;} 
    public Campaign  newCam {get;set;}
    
    public selTipoCampagna(ApexPages.StandardController controller) {
        errSelect=false;
        infoMSG='';
        info='Seleziona in base alla tipologia';
        newCam = new Campaign();   
    }

    public pageReference creaCorsoFormazione() {
    
        // Solamente i TUTOR, l'AMMINISTRATORE e gli utenti DCI possono inserire un Corso di Formazione
        String IdProfiloDCI = [Select Name, Id From Profile Where Name = 'Z_DCI'].Id;
        String IdProfiloAmm = [Select Name, Id From Profile Where Name = :Cost.Profile_Name_Amm].Id;
        User u = [select Z_Utente_Tutor__c from User Where Id = :UserInfo.getUserId()];
        if(u.Z_Utente_Tutor__c == false && UserInfo.getProfileId() != IdProfiloAmm && UserInfo.getProfileId() != IdProfiloDCI) {
            errSelect=true;
            infoMSG='ATTENZIONE: non avete i privilegi per eseguire questa operazione!';
            return null;
        } else {
        
            // Forzo i campi necessari
            newCam.Type = 'Corso di Formazione';
            newCam.OwnerId = UserInfo.getUserId(); 
            newCam.Status = 'Planned';
            
            creaCorsoFormazione = '/apex/creaCorsoFormazione';
            return (new PageReference(creaCorsoFormazione));
        }
    }

    public pageReference creaCampagna() {
    
        // Solamente l'AMMINISTRATORE e gli utenti DCI possono inserire una Campagna != Corso di Formazione
        String IdProfiloDCI = [Select Name, Id From Profile Where Name = 'Z_DCI'].Id;
        String IdProfiloAmm = [Select Name, Id From Profile Where Name = :Cost.Profile_Name_Amm].Id;
        if(UserInfo.getProfileId() != IdProfiloAmm && UserInfo.getProfileId() != IdProfiloDCI) {
            errSelect=true;
            infoMSG='ATTENZIONE: non avete i privilegi per eseguire questa operazione!';
            return null;
        } else {  
        
            // Forzo i campi necessari
            newCam.OwnerId = UserInfo.getUserId(); 
          
            creaCampagna = '/apex/creaCampagna';
            return (new PageReference(creaCampagna));
        }
    }
    
    public PageReference Save()
    {
        return Check(false);
    }
    
    public PageReference SaveAndNew()
    {
        return Check(true);
    }
    
    public PageReference Check(Boolean saveAndNew) {
    
        // Per sicurezza nel caso dei Corsi di Formazione verifico che l'utente sia abilitato all'inserimento del Tipo selezionato
        if(newCam.Type == 'Corso di Formazione') {
            String IdProfiloDCI = [Select Name, Id From Profile Where Name = 'Z_DCI'].Id;
            String IdProfiloAmm = [Select Name, Id From Profile Where Name = :Cost.Profile_Name_Amm].Id;
            User u = [select Z_Utente_Tutor__c from User Where Id = :UserInfo.getUserId()];        
            if(u.Z_Utente_Tutor__c == false && UserInfo.getProfileId() != IdProfiloAmm && UserInfo.getProfileId() != IdProfiloDCI) {
                errSelect=true;
                infoMSG='ATTENZIONE: non avete i privilegi per eseguire questa operazione, non siete abilitati ad inserire Corsi di Formazione!';
                return null;
            }
        }
        
        // Salvataggio
        SavePoint sp = database.setSavePoint();
        Boolean redirect = false;
        try {
            // Inserisco il CORSO/CAMPAGNA
            insert newCam;
            
            // Se si tratta di Corsi di Formazione inserisco gli Stati dei Membri: INVITATO, PARTECIPAZIONE, ISCRIZIONE 
            if(newCam.Type == 'Corso di Formazione') {
            
                List<CampaignMemberStatus> lcmsCorsi = new List<CampaignMemberStatus>();
                Integer[] myInts = new Integer[]{1, 2, 3};
                for (Integer i : myInts) {
                    CampaignMemberStatus cmsCorsi = new CampaignMemberStatus();
                    cmsCorsi.CampaignId = newCam.Id;                    
                    cmsCorsi.SortOrder = i+20;
                    if(i == 1) {
                        cmsCorsi.Label = 'Invitato';
                        cmsCorsi.IsDefault = true;
                        cmsCorsi.HasResponded = false;
                    } else if(i == 2) {
                        cmsCorsi.Label = 'Partecipazione';
                        cmsCorsi.IsDefault = false;
                        cmsCorsi.HasResponded = true;
                    } else if(i == 3) {
                        cmsCorsi.Label = 'Iscrizione';
                        cmsCorsi.IsDefault = false;
                        cmsCorsi.HasResponded = false;
                    }
                    lcmsCorsi.add(cmsCorsi);
                }
                insert lcmsCorsi;
                
                // Cancello gli Stati Membri indesiderati
                List<CampaignMemberStatus> lcms = [select Id from CampaignMemberStatus Where CampaignId = :newCam.Id and Label NOT IN ('Invitato','Partecipazione','Iscrizione')];
                if(!lcms.IsEmpty()) {
                    delete lcms;
                }
            }                     
            
        } catch(DMLException e){            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: errore in inserimento Nuova Campagna/Corso.'+SystemMessage.getWellFormedMessage(e)));
            redirect = true; 
            database.RollBack(sp);
            return null;
        }
        
        // Se l'operazione va a buon fine referenzio la pagina del impianto inserito
        if (!redirect)
            if(!saveAndNew)
                return new PageReference('/'+newCam.Id);
            else
            {
                // Se seleziono Salva e Nuovo
                return null;
            }
        else 
            return null;

    }
    
    public PageReference cancel() {       
        // Ritorno sulla pagina delle Campagne
        return new PageReference('/701/o');
    }
}