public class PrintMembriCorsi {

    public String            idCORSO;
    public Campaign          corso {get;set;}
    public String            logoBTPath {get;set;}
    public String            dataIniziale {get;set;}
    public String            dataFinale {get;set;}
    public String            maxPartecipanti {get;set;}
    public String            numInvitati {get;set;}
    public String            numIscritti {get;set;}
    public String            numPartecipanti {get;set;}
        
    public Boolean           Invitato {get;set;} 
    public Boolean           Iscrizione {get;set;} 
    public Boolean           Partecipazione {get;set;}
    public Boolean           Pranzo {get;set;}
    
    public List<Membri> campMemb {get;set;}
    List<CampaignMember> lCampMemb = new List<CampaignMember>();

    public PrintMembriCorsi (ApexPages.StandardController ctrl) {

        Invitato = false;
        Iscrizione = false;
        Partecipazione = false; 
        Pranzo = false; 

        if(apexpages.currentpage().getparameters().get(Cost.STATO_INVITATO) != null)    Invitato = Boolean.valueOf(apexpages.currentpage().getparameters().get('Invitato'));
        if(apexpages.currentpage().getparameters().get(Cost.STATO_ISCRIZIONE) != null)    Iscrizione = Boolean.valueOf(apexpages.currentpage().getparameters().get('Iscrizione'));
        if(apexpages.currentpage().getparameters().get(Cost.STATO_PARTECIPAZIONE) != null)    Partecipazione = Boolean.valueOf(apexpages.currentpage().getparameters().get('Partecipazione'));
        if(apexpages.currentpage().getparameters().get(Cost.STATO_PRANZO) != null)    Pranzo = Boolean.valueOf(apexpages.currentpage().getparameters().get('Pranzo'));
        
        idCORSO = apexpages.currentpage().getparameters().get('idCORSO'); 
        
        corso = [Select EndDate,Name,OwnerId,StartDate,Status,Type,Z_CF_Chiusura_Forzata__c,Z_CF_DataFineIscr__c,Z_CF_DataInizioIscri__c,Description,
                 Z_CF_Durata_Corso__c,Z_CF_Iscritti_non_presenti__c,Z_CF_Localita__c,Z_CF_MaxPart__c,Z_CF_Num_Invitati_non_presenti__c,
                 Z_CF_Num_Invitati__c,Z_CF_Num_Iscritti__c,Z_CF_Num_Partecipanti__c,Z_CF_Partecipanti_non_iscritti__c,Z_CF_Posti_Disponibili__c 
                 FROM Campaign where Id = :idCORSO];
        
        // Inserisco il LOGO BT   
        PDFImages__c imgCustSett = PDFImages__c.getInstance();
        logoBTPath=imgCustSett.logoBT__c;
        
        // Recupero i campi speciali
        if(corso.StartDate != null)    dataIniziale = DateTime.newInstance(corso.StartDate.year(), corso.StartDate.month(), corso.StartDate.day()).format('dd/MM/yyyy');
        if(corso.EndDate != null)    dataFinale = DateTime.newInstance(corso.EndDate.year(), corso.EndDate.month(), corso.EndDate.day()).format('dd/MM/yyyy');
        if(corso.Z_CF_MaxPart__c != null) {
            maxPartecipanti = String.valueOf(corso.Z_CF_MaxPart__c.intValue());
        } else {
            maxPartecipanti = '0';
        }
        if(corso.Z_CF_Num_Invitati__c != null) {
            numInvitati = String.valueOf(corso.Z_CF_Num_Invitati__c.intValue());
        } else {
            numInvitati = '0';
        }
        if(corso.Z_CF_Num_Iscritti__c != null) {
            numIscritti = String.valueOf(corso.Z_CF_Num_Iscritti__c.intValue());
        } else {
            numIscritti = '0';
        }
        if(corso.Z_CF_Num_Partecipanti__c != null) {
            numPartecipanti = String.valueOf(corso.Z_CF_Num_Partecipanti__c.intValue());
        } else {
            numPartecipanti = '0';
        }
        
        campMemb = new List<Membri>();
        
        // Recupero i Membri in stato INVITATO
        if(Invitato) {            
            lCampMemb = [select CampaignId,Codice_Servizi__c,ContactId,CreatedById,CreatedDate,FirstRespondedDate,HasResponded,Id,LastModifiedById,
                         LastModifiedDate,Status,Z_Presenza_a_pranzo__c,Z_Selected__c,Z_RagSociale__c,Z_Nome__c,Z_Cognome__c,
                         Contact.Account.Name 
                         FROM CampaignMember where CampaignId = :idCORSO and Status = :Cost.STATO_INVITATO and isDeleted = false
                         ORDER BY Contact.LastName];
            
            for(CampaignMember cm : lCampMemb)
            {
                campMemb.add(new Membri(cm.ContactId,cm.Z_RagSociale__c,cm.Z_Nome__c,cm.Z_Cognome__c,cm.Status,cm.Z_Presenza_a_pranzo__c));
            }
        }
        
        // Recupero i Membri in stato ISCRIZIONE 
        if(Iscrizione) {
            lCampMemb = [select CampaignId,Codice_Servizi__c,ContactId,CreatedById,CreatedDate,FirstRespondedDate,HasResponded,Id,LastModifiedById,
                         LastModifiedDate,Status,Z_Presenza_a_pranzo__c,Z_Selected__c,Z_RagSociale__c,Z_Nome__c,Z_Cognome__c,
                         Contact.Account.Name 
                         FROM CampaignMember where CampaignId = :idCORSO and Status = :Cost.STATO_ISCRIZIONE and isDeleted = false
                         ORDER BY Contact.LastName];
            
            for(CampaignMember cm : lCampMemb)
            {
                campMemb.add(new Membri(cm.ContactId,cm.Z_RagSociale__c,cm.Z_Nome__c,cm.Z_Cognome__c,cm.Status,cm.Z_Presenza_a_pranzo__c));
            }
        }
        
        // Recupero i Membri in stato PARTECIPAZIONE
        if(Partecipazione) {
            lCampMemb = [select CampaignId,Codice_Servizi__c,ContactId,CreatedById,CreatedDate,FirstRespondedDate,HasResponded,Id,LastModifiedById,
                         LastModifiedDate,Status,Z_Presenza_a_pranzo__c,Z_Selected__c,Z_RagSociale__c,Z_Nome__c,Z_Cognome__c,
                         Contact.Account.Name
                         FROM CampaignMember where CampaignId = :idCORSO and Status = :Cost.STATO_PARTECIPAZIONE and isDeleted = false
                         ORDER BY Contact.LastName];
            
            for(CampaignMember cm : lCampMemb)
            {
                campMemb.add(new Membri(cm.ContactId,cm.Z_RagSociale__c,cm.Z_Nome__c,cm.Z_Cognome__c,cm.Status,cm.Z_Presenza_a_pranzo__c));
            }
        }

        // Recupero i Membri in stato PRESENZA A PRANZO
        if(Pranzo) {
            lCampMemb = [select CampaignId,Codice_Servizi__c,ContactId,CreatedById,CreatedDate,FirstRespondedDate,HasResponded,Id,LastModifiedById,
                         LastModifiedDate,Status,Z_Presenza_a_pranzo__c,Z_Selected__c,Z_RagSociale__c,Z_Nome__c,Z_Cognome__c,
                         Contact.Account.Name 
                         FROM CampaignMember where CampaignId = :idCORSO and Z_Presenza_a_pranzo__c = true and isDeleted = false
                         ORDER BY Contact.LastName];
            
            // Escludo i Membri eventualmente già selezionati con gli stati precedenti
            List<Membri> campMembPranzo = new List<Membri>();
            for(CampaignMember cm : lCampMemb)
            {
                if(!campMemb.isEmpty()) {
                    for(Membri m : campMemb) {
                        if(cm.ContactId != m.ContactId && cm.Z_Presenza_a_pranzo__c && m.Pranzo == true) {
                            campMembPranzo.add(new Membri(cm.ContactId,cm.Z_RagSociale__c,cm.Z_Nome__c,cm.Z_Cognome__c,cm.Status,cm.Z_Presenza_a_pranzo__c));
                        }
                    }  
                } else {
                    campMembPranzo.add(new Membri(cm.ContactId,cm.Z_RagSociale__c,cm.Z_Nome__c,cm.Z_Cognome__c,cm.Status,cm.Z_Presenza_a_pranzo__c));                        
                }             
            }
            if(!campMembPranzo.isEmpty()) {
                for(Membri m : campMembPranzo) {
                    campMemb.add(new Membri(m.ContactId,m.Societa,m.Nome,m.Cognome,m.stato,m.Pranzo));
                }
            }
        }
        
    }
    
    public class Membri {
    
        public String ContactId {get;set;}
        public String Societa {get;set;}
        public String Nome {get;set;}
        public String Cognome {get;set;}
        public String Stato {get;set;}
        public Boolean Pranzo {get;set;}
                
        public Membri (String ContactId,String Societa,String Nome,String Cognome,String Stato,Boolean Pranzo) {
        
            this.ContactId = ContactId;
            this.Societa = Societa;
            this.Nome = Nome;
            this.Cognome = Cognome;    
            this.Stato = Stato;  
            this.Pranzo = Pranzo;
        } 
    }

}