/* Classe che gestisce l'iscrizione ai Corsi/Campagne dei Nominativi 
    Classe di test: Test_Corsi
*/
public class SelezioneCorsiLead {

    public String                      	idLead;
    public String                      	corso {get; set;}
    //public String                      	loca {get; set;}
    //public String                      	prov {get; set;}
    public String						email {get; set;}
    public String                      	cellulare {get; set;} // Ticket 00024268 - Pulsanti invito nominativi/lead 
    //public Integer                     	numGiorni {get; set;}
    public Boolean                     	isError {get; set;}
    public Boolean                     	isErrorCli {get; set;}
    public List<CustomCorso>           	customCorso {get; set;}
    //public List<Campaign>              	lCorsi {get; set;}
    public List<CampaignMember>        	lCorsiSelezionati {get; set;}
    public Lead                        	lead {get; set;}
    //public Account                     	cliente {get; set;}
    
    public SelezioneCorsiLead(ApexPages.StandardController controller) {
        try{
        	idLead = ApexPages.currentPage().getParameters().get('idLead');
        	lead = [Select Id, Name, State, Company, Z_UtentePortale__c, Z_Area__c, Email, Z_ID_Lead__c, Z_Macrocategoria__c, MobilePhone  
                    From Lead Where Id = :idLead];
        } catch(exception e){
            Lead temp = (Lead)controller.getRecord();
			idLead = temp.id;
        	lead = [Select Id, Name, State, Company, Z_UtentePortale__c, Z_Area__c, Email, Z_ID_Lead__c, Z_Macrocategoria__c, MobilePhone  
                    From Lead Where Id = :idLead];
        }
        email		= lead.Email;
        cellulare	= lead.MobilePhone;
        
        // 12/06/18, EScudo: changed Z_region_Utente__c with Z_Area__c
        User u = [Select Id, Name, Alias, Profile.Name, Z_Area__c //Z_region_Utente__c,
        			From User
        			Where Id = :UserInfo.GetUserId()];
        
        isError		= false;
        isErrorCli 	= false;
        
        if(u.Alias != 'DSI' && !u.Profile.Name.contains('FOR') && !u.Profile.Name.contains('Amministratore')) {
            if(u.Profile.Name.contains('FTC')) {
				// 12/06/18, EScudo: changed Region with Area
               	// if(lead.Z_Region__c != u.Z_region_Utente__c.substring(1)) {
                if(lead.Z_Area__c != u.Z_Area__c) {
                    SystemMessage.messageWarning('Potete iscrivere ai Corsi di Formazione solo i Lead della vostra Area di appartenenza!');
                    isError 	= true;
                    isErrorCli 	= true;
                }
            } else {
                SystemMessage.messageWarning('Non avete i privilegi per eseguire questa operazione!');
                isError 	= true;
                isErrorCli 	= true;
            }
        }   
    }
    
    public PageReference findCorso() {
    
        try {
            System.debug('IscrizioneCorso - Start');
            String info = corso;
            if(info == null)
                info = '';
            
            customCorso = New List < CustomCorso > ();
    
            lCorsiSelezionati = new List < CampaignMember > ();
            lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where LeadId = : lead.Id];
            //        try  {
            System.debug('***DENTRO');
            //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)
    
            String whereCondition = ' WHERE StartDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Type = \'Corso di Formazione\'';
            // 12/06/18, EScudo: changed Region with Area and Z_TargetRegion__c with Z_TargetArea__c
            //if (lead.Z_Region__c != '' && lead.Z_Region__c != null)
            //    whereCondition = whereCondition + ' AND (Z_TargetRegion__c INCLUDES (\'' + lead.Z_Region__c + '\') OR Z_TargetRegion__c = null)';
            if (lead.Z_Area__c != '' && lead.Z_Area__c != null)
                whereCondition = whereCondition + ' AND (Z_TargetArea__c INCLUDES (\'' + lead.Z_Area__c + '\') OR Z_TargetArea__c = null)';
    
            if (lead.State != '' && lead.State != null)
                whereCondition = whereCondition + ' AND (Z_TargetProvincia__c INCLUDES (\'' + lead.State + '\') OR Z_TargetProvincia__c = null)';
    
            if (lead.Z_Macrocategoria__c != '' && lead.Z_Macrocategoria__c != null)
                whereCondition = whereCondition + ' AND (Z_TargetMacrocategoria__c INCLUDES (\'' + lead.Z_Macrocategoria__c + '\')  OR Z_TargetMacrocategoria__c = null)';
            
            whereCondition = whereCondition + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');
    
            String whereCondition1 = ' WHERE StartDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Tutti\' and Type = \'Corso di Formazione\''  + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');
    
            System.debug('***Query Where Condition : ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition);
            System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition1);
            System.debug('***DENTRO_3');
      
            info = '%' + info + '%';

            Map < ID, sObject > map2 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_CF_DataInizioIscri__c,Z_CF_DataFineIscr__c,Z_CF_Provincia__c,Z_CF_Durata_Corso__c,Z_CF_Posti_Disponibili__c,Z_CF_Selezionato__c,NumberOfContacts,Z_CF_Chiusura_Forzata__c,Z_CF_Localita__c,Z_CF_MaxPart__c  from Campaign' + whereCondition1));
            Map < ID, sObject > map3 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_CF_DataInizioIscri__c,Z_CF_DataFineIscr__c,Z_CF_Provincia__c,Z_CF_Durata_Corso__c,Z_CF_Posti_Disponibili__c,Z_CF_Selezionato__c,NumberOfContacts,Z_CF_Chiusura_Forzata__c,Z_CF_Localita__c,Z_CF_MaxPart__c  from Campaign' + whereCondition));
      
            System.debug('***Query Where Condition : ' + 'Select Id,Status,Name from Campaign' + whereCondition);
            System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name from Campaign' + whereCondition1);
    
            Set < Id > set2 = new Set < Id > ();
            Set < Id > set3 = new Set < Id > ();

            if (map3.size() > 0) //	Tutte le campagne Attive con i filtri per Target Criteri se presenti
            {
                System.debug('SelezioneCorsi.apxc - map3 > 0');
                for (sObject lcm3: map3.values()) {
                    System.debug('SelezioneCorsi.apxc - map3 > 0');
                    if (!set3.contains((Id) lcm3.get('Id'))) {
                        System.debug('SelezioneCorsi.apxc - map3 > 0');
                        set3.add((Id) lcm3.get('Id'));
                        //listCamp.add(new Camp((Campaign)lcm3,Acc,Contatto,false));
                        customCorso.add(getCustomCorso(lCorsiSelezionati, (Campaign) lcm3));
                    }
                }
            }
    
            if (map2.size() > 0) //	Tutte le campagne Attive 
            {
                for (sObject lcm2: map2.values()) {
                    if (!set3.contains((Id) lcm2.get('Id'))) {
                        set2.add((Id) lcm2.get('Id'));
                        //listCamp.add(new Camp((Campaign)lcm2,Acc,Contatto,false));
                        customCorso.add(getCustomCorso(lCorsiSelezionati, (Campaign) lcm2));
                    } else {
                        System.debug('***Contenuto in set3' + lcm2.Id);
                    }
                }
            }
            System.debug('SelezioneCorsi.apxc - customCorso ' + JSON.serialize(customCorso));
            return null;
        } catch(Exception e) {
            return SystemMessage.controllerError('SelezioneCorsi', e);
        }
    
        return null;
    }

    public PageReference saveInv() {
        
        try {
            System.debug('SelezioneCorsiLead.apxc - saveInv - Email saving: ' + email);
            lead.Email = email;
            update lead;
        } catch(Exception e){
            System.debug('SelezioneCorsiLead.apxc - saveInv - Error during email update: ' + e.getMessage());
            SystemMessage.messageError(e);
            isError = true;
            return null;
        }
        
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            SystemMessage.messageWarning('Occorre cercare almeno un corso!');
            isError = true;
            return null;
        } else {
            if(customCorso!=null) {
                Boolean found = false;
                for(CustomCorso cc: customCorso) {
                    if(cc.corso.Z_CF_Selezionato__c) {
                        found = true;
                        break;
                    }
                }
                if(!found) {
                    SystemMessage.messageWarning('Occorre selezionare almeno un corso!');
                    isError = true;
                    return null;
                } else {
                    for(CustomCorso cc: customCorso) {
                        
                        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già invitato / iscritto
                        if(cc.corso.Z_CF_Selezionato__c && cc.invitato) {
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile selezionare il corso '+corso+' perché il lead risulta già invitato!');
                            isError = true;
                            return null;
                        }
                        if(cc.corso.Z_CF_Selezionato__c && cc.selezionato) {
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile invitare il lead al corso '+corso+' perché risulta già iscritto!');
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che l'utente abbia un indirizzo di posta
                        if(email == '' || email == null || email == Cost.EMAIL_DEFAULT) {
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile invitare il lead al corso '+corso+' perché non ha un indirizzo email!');
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che non siano state chiuse le iscrizioni al corso
                        if(cc.corso.Z_CF_Selezionato__c) {
                            if(verificaChiusura(cc.corso.Id)) {
                                String corso = cc.corso.Name;
                                findCorso();
                                SystemMessage.messageWarning('Non è possibile invitare il lead al corso '+corso+' perché sono state chiuse le iscrizioni!');
                                isError = true;
                                return null;
                            }
                        }                       
                    }
                }
            }
        }
    
        if(customCorso!=null) {
            List<CampaignMember> lCorsiSel = new List<CampaignMember>();
            for(CustomCorso cc: customCorso) {
                if(cc.corso.Z_CF_Selezionato__c) {
                    CampaignMember corsoSel = new CampaignMember();
                    corsoSel.CampaignId			= cc.corso.Id;
                    corsoSel.LeadId				= idLead;
                    corsoSel.Status				= Cost.STATO_INVITATO;
                    corsoSel.EmailEventi__c		= email; // Ticket 00024268 - Pulsanti invito nominativi/lead
                    corsoSel.CellEventi__c		= cellulare; // Ticket 00024268 - Pulsanti invito nominativi/lead
                    lCorsiSel.add(corsoSel);
                }
            }
            // Se ho selezionato nuovi corsi li vado ad aggiornare e ricarico la pagina
            if(!lCorsiSel.isEmpty()) {
                try {
                    insert lCorsiSel;
                    findCorso();
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Corsi', e);
                }
            }
        }
        return null;
  
    }

    public PageReference annulla() {
    
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            SystemMessage.messageWarning('Occorre cercare almeno un corso!');
            isError = true;
            return null;
        } else {
            if(customCorso!=null) {
                Boolean found = false;
                for(CustomCorso cc: customCorso) {
                    if(cc.corso.Z_CF_Selezionato__c) {
                        found = true;
                        break;
                    }
                }
                if(!found) {
                    SystemMessage.messageWarning('Occorre selezionare almeno un corso!');
                    isError = true;
                    return null;                
                } else {
                    // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta già non essere invitato/iscritto
                    for(CustomCorso cc: customCorso) {
                        if(cc.corso.Z_CF_Selezionato__c) {
                            if(!cc.invitato) {
                                if(!cc.selezionato) {
                                    String corso = cc.corso.Name;
                                    SystemMessage.messageWarning('Non è possibile annullare l\'invito-iscrizione al corso '+corso+' perché non risultate invitati-iscritti!');
                                    isError = true;
                                    return null;
                                }
                            }
                        }
                    }                
                }
            }
        }
        if(customCorso!=null) {        
            
            // Cerco i corsi di cui annullare l'invito/iscrizione/pranzo
            List<CampaignMember> lCorsiSel = new List<CampaignMember>();
            List<Campaign> lCorsi = new List<Campaign>();
            for(CustomCorso cc: customCorso) {
                if(cc.corso.Z_CF_Selezionato__c) {
                    Campaign co = new Campaign();
                    co.Id = cc.corso.Id;
                    lCorsi.add(co);
                }
            }
            lCorsiSel = [Select Id, ContactId, CampaignId From CampaignMember Where CampaignId IN :lCorsi and LeadId = :idLead];
            
            // Vado a cancellare il lead dalla CampaignMember del corso selezionato e ricarico la pagina
            if(!lCorsiSel.isEmpty()) {
                try {
                    delete lCorsiSel;
                    findCorso();
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Corsi', e);
                }
            }
        }
    
    
        return null;
    }
    
    public static CustomCorso getCustomCorso(List<CampaignMember> lCorsiSelezionati, Campaign c){
        if (!lCorsiSelezionati.isEmpty()) {
            Boolean invitato = false;
            Boolean found = false;
            Boolean pranzo = false;
            for (CampaignMember cm: lCorsiSelezionati) {
                if (cm.CampaignId == c.Id) {
                    if (cm.Status == Cost.STATO_INVITATO) {
                        invitato = true;
                    }
                    if (cm.Status == Cost.STATO_ISCRIZIONE) {
                        found = true;
                    }
                    if (cm.Z_Presenza_a_pranzo__c) {
                        pranzo = true;
                    }
                    break;
                }
            }
            return New CustomCorso(invitato, found, pranzo, c);
        } else {
        	return New CustomCorso(false, false, false, c);
        }
    }
    
    public Boolean verificaChiusura(String idCamp) {
        Boolean ret = false;
        List<Campaign> lc = [Select Id, Name, Z_CF_Chiusura_Forzata__c From Campaign Where Id = :idCamp and Z_CF_Chiusura_Forzata__c = true];     
        if(!lc.isEmpty())
            ret = true;
        return ret;    
    }
        
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idLead);
        page.setRedirect(true);
        return page;
    } 
    
    public class CustomCorso {         
        public Boolean        invitato {get; set;}                                   
        public Boolean        selezionato {get; set;} 
        public Boolean        pranzo {get; set;}
        public Campaign       corso {get; set;}                                        
        public CustomCorso (Boolean inv,Boolean sel,Boolean pra,Campaign c) {                                                      
            invitato = inv;
            selezionato = sel;
            pranzo = pra;
            corso = c;             
        }        
    }
    
}