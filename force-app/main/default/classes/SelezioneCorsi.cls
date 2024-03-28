/* Classe che gestisce l'iscrizione ai Corsi/Campagne dei Nominativi 
    Classe di test: Test_Corsi
*/
public class SelezioneCorsi {

    public String                      idNom;
    public String                      corso {get; set;}
    //public String                      loca {get; set;}
    public String                      email {get; set;}
    public String                      cellulare {get; set;} // Ticket 00024268 - Pulsanti invito nominativi/lead 
    //public String                      prov {get; set;}
    //public Integer                     numGiorni {get; set;}
    public Boolean                     isError {get; set;}
    public Boolean                     isErrorCli {get; set;}
    public List<CustomCorso>           customCorso {get; set;}
    //public List<Campaign>              lCorsi {get; set;}
    public List<CampaignMember>        lCorsiSelezionati {get; set;}
    public Contact                     nominativo {get; set;}
    public Account                     cliente {get; set;}
    
    public SelezioneCorsi(ApexPages.StandardController controller) {
        try{
        	idNom = ApexPages.currentPage().getParameters().get('idNom');
        	nominativo = [Select Id, Name, AccountId, Z_UtentePortale__c, Email, MobilePhone From Contact Where Id = :idNom];
        } catch(exception e){
            Contact temp = (Contact)controller.getRecord();
			idNom = temp.id;
        	nominativo = [Select Id, Name, AccountId, Z_UtentePortale__c, Email, MobilePhone From Contact Where Id = :idNom];
        }
        email		= nominativo.email;
        cellulare	= nominativo.MobilePhone;
        
        //25/06/2018:ABorsani: sostituito campo Z_Region__c con Z_MacroArea__c CRM-1073: nuova org vendita
        cliente = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c //Z_Region__c
        			From Account
        			Where Id = :nominativo.AccountId];
        			
        //25/06/2018:ABorsani: sostituito campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
        User u = [Select Id, Name, Alias, Profile.Name, Z_Area__c //Z_region_Utente__c
        			From User
        			Where Id = :UserInfo.GetUserId()];
        			
        isError = false;
        isErrorCli = false;
        
        if(u.Alias != 'DSI' && !u.Profile.Name.contains('FOR') && !u.Profile.Name.contains('Amministratore')) {
            if(u.Profile.Name.contains('FTC')) {
            	
            	//25/06/2018:ABorsani: sostituito campo Z_Region__c con Z_MacroArea__c e Z_Region_Utente__c con Z_Area__c
            	//						 CRM-1073: nuova org vendita
                //if(cliente.Z_Region__c != u.Z_region_Utente__c.substring(1)) {
                if(cliente.Z_MacroArea__c != u.Z_Area__c) {
                    SystemMessage.messageWarning('Potete iscrivere ai Corsi di Formazione solo i nominativi dei clienti della vostra Region di appartenenza!');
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
            Account Acc;
            Contact Contatto;
            String info = corso;
            if(info == null)
                info = '';
            
            customCorso = New List < CustomCorso > ();
    
            lCorsiSelezionati = new List < CampaignMember > ();
            lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c
            					From CampaignMember
            					Where ContactId = : idNom];
            //        try  {
            System.debug('***DENTRO');
            //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)
    
    
            Contatto = [Select Id, AccountId, Name
            			From Contact
            			Where Id = : idNom];
            			
            Acc = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c, Z_Provincia_sede_legale__c, Z_MacroCat__c
            		From Account
            		Where Id = : Contatto.AccountId];
    
            String whereCondition = ' WHERE StartDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Type = \'Corso di Formazione\'';
            // 12/06/18, EScudo: changed Region with MacroArea and Z_TargetRegion__c with Z_TargetArea__c
            //if (Acc.Z_Region__c != '' && Acc.Z_Region__c != null)
            //    whereCondition = whereCondition + ' AND (Z_TargetRegion__c INCLUDES (\'' + Acc.Z_Region__c + '\') OR Z_TargetRegion__c = null)';
            if (String.isNotBlank(Acc.Z_MacroArea__c))
                whereCondition = whereCondition + ' AND (Z_TargetArea__c INCLUDES (\'' + Acc.Z_MacroArea__c + '\') OR Z_TargetArea__c = null)';
    
            if (Acc.Z_Provincia_sede_legale__c != '' && Acc.Z_Provincia_sede_legale__c != null)
                whereCondition = whereCondition + ' AND (Z_TargetProvincia__c INCLUDES (\'' + Acc.Z_Provincia_sede_legale__c + '\') OR Z_TargetProvincia__c = null)';
    
            if (Acc.Z_MacroCat__c != '' && Acc.Z_MacroCat__c != null)
                whereCondition = whereCondition + ' AND (Z_TargetMacrocategoria__c INCLUDES (\'' + Acc.Z_MacroCat__c + '\')  OR Z_TargetMacrocategoria__c = null)';
            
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
        
        System.debug('SelezioneCorsi.apxc - saveInv');
        // INIZIO - Ticket 00024268 - Pulsanti invito nominativi/lead
        /*
        try {
        	System.debug('SelezioneCorsi.apxc - saveInv - Email: ' + email);
        	
            nominativo.Email = email;
            update nominativo;
        	System.debug('SelezioneCorsi.apxc - saveInv - Email: ' + email);
        	
        } catch(Exception e){
            System.debug('SelezioneCorsi.apxc - saveInv - Error during email update: ' + e.getMessage());
            SystemMessage.messageError(e);
            isError = true;
            return null;
        }
        */
        // FINE - Ticket 00024268 - Pulsanti invito nominativi/lead 
        
        
        // Segnalo errori
        if(lCorsiSelezionati==null) {
        	System.debug('SelezioneCorsi.apxc - saveInv - Corsi non selezionati');
            SystemMessage.messageWarning('Occorre selezionare almeno un corso!');
            isError = true;
            return null;
        } else {
        	System.debug('SelezioneCorsi.apxc - saveInv - Corsi selezionati');
            if(customCorso!=null) {
        		System.debug('SelezioneCorsi.apxc - saveInv - customCorso valorizzato');
                Boolean found = false;
                for(CustomCorso cc: customCorso) {
                    if(cc.corso.Z_CF_Selezionato__c) {
                        found = true;
                        break;
                    }
                }
        		System.debug('SelezioneCorsi.apxc - saveInv - corso selezionato trovato = ' + found);
                if(!found) {
                    SystemMessage.messageWarning('Occorre selezionare almeno un corso!');
                    isError = true;
                    return null;                
                } else {                   
                    for(CustomCorso cc: customCorso) {
                        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già invitato / iscritto
                        if(cc.corso.Z_CF_Selezionato__c && cc.invitato) {
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile selezionare il corso '+corso+' perché il nominativo risulta già invitato!');
                            isError = true;
                            return null;
                        }
                        if(cc.corso.Z_CF_Selezionato__c && cc.selezionato) {
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile invitare il nominativo al corso '+corso+' perché risulta già iscritto!');
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che l'utente abbia un indirizzo di posta
                        //if(nominativo.Email == '' || nominativo.Email == null || nominativo.Email == Cost.EMAIL_DEFAULT) {  Ticket 00024268 - Pulsanti invito nominativi/lead 
                        if(email == '' || email == null || email == Cost.EMAIL_DEFAULT) { // Ticket 00024268 - Pulsanti invito nominativi/lead 
                            String corso = cc.corso.Name;
                            SystemMessage.messageWarning('Non è possibile invitare il nominativo al corso '+corso+' perché non ha un indirizzo email!');
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che non siano state chiuse le iscrizioni al corso
                        if(cc.corso.Z_CF_Selezionato__c) {
                            if(verificaChiusura(cc.corso.Id)) {
                                String corso = cc.corso.Name;
                                findCorso();
                                SystemMessage.messageWarning('Non è possibile invitare il nominativo al corso '+corso+' perché sono state chiuse le iscrizioni!');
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
        		System.debug('SelezioneCorsi.apxc - saveInv - customCorso: ' + JSON.serialize(cc));
                if(cc.corso.Z_CF_Selezionato__c) {
        			System.debug('SelezioneCorsi.apxc - saveInv - selected');
                    CampaignMember corsoSel		= new CampaignMember();
                    corsoSel.CampaignId			= cc.corso.Id;
                    corsoSel.ContactId			= idNom;
                    corsoSel.Status				= Cost.STATO_INVITATO;
                    corsoSel.EmailEventi__c		= email; // Ticket 00024268 - Pulsanti invito nominativi/lead 
                    corsoSel.CellEventi__c		= cellulare; // Ticket 00024268 - Pulsanti invito nominativi/lead 
                    lCorsiSel.add(corsoSel);
                }
            }
            // Se ho selezionato nuovi corsi li vado ad aggiornare e ricarico la pagina
            if(!lCorsiSel.isEmpty()) {
                try {
        			System.debug('SelezioneCorsi.apxc - saveInv - inserted');
                    insert lCorsiSel;
                    findCorso();
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Corsi', e);
                }
            }
        }
        return null;
  
    }
/*
    public PageReference saveIscr() {
    
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre cercare almeno un corso!');
            ApexPages.addMessage(m);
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
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare almeno un corso!');
                    ApexPages.addMessage(m);
                    isError = true;
                    return null;                
                } else {
                    for(CustomCorso cc: customCorso) {

                        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già iscritto
                        if(cc.corso.Z_CF_Selezionato__c && cc.selezionato) {
                            String corso = cc.corso.Name;
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile selezionare il corso '+corso+' perché il nominativo risulta già iscritto!');
                            ApexPages.addMessage(m);
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che non siano state chiuse le iscrizioni al corso
                        if(cc.corso.Z_CF_Selezionato__c) {
                            // Se è già invitato lo posso iscrivere
                            if(!cc.invitato) {
                                if(verificaChiusura(cc.corso.Id)) {
                                    String corso = cc.corso.Name;
                                    findCorso();
                                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile iscrivere il nominativo al corso '+corso+' perché sono state chiuse le iscrizioni!');
                                    ApexPages.addMessage(m);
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
            List<Campaign> lCorsiChanged = new List<Campaign>();
            List<CampaignMember> lCorsiSel = new List<CampaignMember>();
            for(CustomCorso cc: customCorso) {
                if(cc.corso.Z_CF_Selezionato__c) {
                    if(cc.invitato) {
                        Campaign co = new Campaign();
                        co.Id = cc.corso.Id;
                        lCorsiChanged.add(co);
                    } else {
                        CampaignMember corsoSel = new CampaignMember();
                        corsoSel.CampaignId = cc.corso.Id;
                        corsoSel.ContactId = idNom;
                        corsoSel.Status = Cost.STATO_ISCRIZIONE;
                        lCorsiSel.add(corsoSel);
                    }
                }
            }
            
            // Se ho selezionato nuovi corsi li vado ad aggiornare
            if(!lCorsiSel.isEmpty()) {
                try {
                    insert lCorsiSel;                    
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Corsi', e);
                }
            }
            
            // Se ho modificato corsi già esistenti li vado ad aggiornare
            if(!lCorsiChanged.isEmpty()) {
                List<CampaignMember> lCorsiToChange = new List<CampaignMember>();
                lCorsiToChange = [Select Id, ContactId, CampaignId, Status From CampaignMember Where CampaignId IN :lCorsiChanged and ContactId = :idNom];
                
                if(!lCorsiToChange.isEmpty()) {
                    List<CampaignMember> lCorsiToUpd = new List<CampaignMember>();
                    for(CampaignMember cm: lCorsiToChange) {
                        cm.Status = Cost.STATO_ISCRIZIONE; 
                    }                    
                    try {
                        update lCorsiToChange;                    
                    } catch(Exception e) {
                        return SystemMessage.controllerError('Salvataggio Corsi', e);
                    }                    
                }
            }
            
            // Ricarico i corsi
            findCorso();
        }
        return null;
    }
*/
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
            lCorsiSel = [Select Id, ContactId, CampaignId From CampaignMember Where CampaignId IN :lCorsi and ContactId = :idNom];          
            
            // Vado a cancellare il nominativo dalla CampaignMember del corso selezionato e ricarico la pagina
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
   /* 
    public PageReference savePranzo() {
    
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre cercare almeno un corso!');
            ApexPages.addMessage(m);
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
                    ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Occorre selezionare almeno un corso!');
                    ApexPages.addMessage(m);
                    isError = true;
                    return null;                
                } else {                    
                    for(CustomCorso cc: customCorso) {

                        // Verifico che l'utente sia iscritto al corso per poterlo iscrivere al pranzo
                        if(cc.corso.Z_CF_Selezionato__c && !cc.selezionato) {
                            String corso = cc.corso.Name;
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Per il corso '+corso+' non è possibile prenotare il pranzo al nominativo perché non risulta ancora iscritto!');
                            ApexPages.addMessage(m);
                            isError = true;
                            return null;
                        }
                                            
                    }
                }
            }
        } 
    
        if(customCorso!=null) {        
            List<Campaign> lCorsiChanged = new List<Campaign>();
            for(CustomCorso cc: customCorso) {
                if(cc.corso.Z_CF_Selezionato__c && cc.selezionato) {
                    Campaign co = new Campaign();
                    co.Id = cc.corso.Id;
                    lCorsiChanged.add(co);
                }
            }
            
            // Seleziono/deseleziono il flag Pranzo per i corsi selezionati
            if(!lCorsiChanged.isEmpty()) {
                List<CampaignMember> lCorsiToChange = new List<CampaignMember>();
                lCorsiToChange = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where CampaignId IN :lCorsiChanged and ContactId = :idNom];
                
                if(!lCorsiToChange.isEmpty()) {
                    List<CampaignMember> lCorsiToUpd = new List<CampaignMember>();
                    for(CampaignMember cm: lCorsiToChange) {
                        if(!cm.Z_Presenza_a_pranzo__c)
                            cm.Z_Presenza_a_pranzo__c = true;
                        else
                            cm.Z_Presenza_a_pranzo__c = false;
                    }                    
                    try {
                        update lCorsiToChange;                    
                    } catch(Exception e) {
                        return SystemMessage.controllerError('Salvataggio Corsi', e);
                    }                    
                }
            }
            
            // Ricarico i corsi
            findCorso();
        }
        return null;
    }
    */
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
        PageReference page = new PageReference('/'+idNom);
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