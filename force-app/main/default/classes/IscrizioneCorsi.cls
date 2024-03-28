// Daniele Tecci 22/11/2016

public without sharing class IscrizioneCorsi {
    @AuraEnabled
    public static Map<String,String> getContactInfo(String contactId){
        
        Map<String,String> nom = new Map<String,String>();
        Contact nominativo = [Select AccountId, Z_UtentePortale__c, Name, Email, MobilePhone From Contact Where Id = :contactId];
        Account cliente = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c From Account Where Id = :nominativo.AccountId];
        User u = [Select Id, Name, Z_Area__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
        if(u.Alias != 'DSI' && !u.Profile.Name.contains('FOR') && !u.Profile.Name.contains('Amministratore')) {
            if(u.Profile.Name.contains('FTC')) {
                //if(cliente.Z_Region__c != u.Z_region_Utente__c.substring(1)) {
                if(cliente.Z_MacroArea__c != u.Z_Area__c) {
                    nom.put('errorMessage','Potete iscrivere ai Corsi di Formazione solo i nominativi dei clienti della vostra Area di appartenenza!');
                    return nom;
                }
            } else {
                nom.put('errorMessage','Non avete i privilegi per eseguire questa operazione!');
                return nom;
            }
        }
        
        
        nom.put('contactEmail', nominativo.Email);
        nom.put('contactCell', nominativo.MobilePhone); // Ticket 00024268 - Pulsanti invito nominativi/lead
        nom.put('contactName', nominativo.Name);
        nom.put('accountName', cliente.Name);
        nom.put('showEmail', (nominativo.Z_UtentePortale__c) ? 'hide' : 'show');
        return nom;
    }
    
    @AuraEnabled
    public static Map<String,String> getLeadInfo(String leadId){
        
        Map<String,String> nom = new Map<String,String>();
        Lead lead = [Select Name, Z_Area__c, Z_UtentePortale__c, Company, Email From Lead Where Id = :leadId];
        User u = [Select Id, Name, Z_Area__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
        if(u.Alias != 'DSI' && !u.Profile.Name.contains('FOR') && !u.Profile.Name.contains('Amministratore')) {
            if(u.Profile.Name.contains('FTC')) {
                // 12/06/18, EScudo: changed Region with Area
                //if(lead.Z_Region__c != u.Z_region_Utente__c.substring(1)) {
                if(lead.Z_Area__c != u.Z_Area__c) {
                    nom.put('errorMessage','Potete iscrivere ai Corsi di Formazione solo i lead della vostra Area di appartenenza!');
                    return nom;
                }
            } else {
                nom.put('errorMessage','Non avete i privilegi per eseguire questa operazione!');
                return nom;
            }
        }
        
        
        nom.put('contactEmail', lead.Email);
        nom.put('contactName', lead.Name);
        nom.put('accountName', lead.Company);
        nom.put('showEmail', (lead.Z_UtentePortale__c) ? 'hide' : 'show');
        return nom;
    }
    
    @AuraEnabled
    public static String getCampaigns(String info, String idNom, String objType) {
        System.debug('IscrizioneCorsi.apxc - getCampaigns');
        Date dt = date.Today();
        List < Campaign > lCorsi = new List < Campaign > ();
        List < List < SObject >> searchList = new List<List<SObject>>();
        List < CampaignMember > lCorsiSelezionati = new List < CampaignMember > ();
        if(objType.compareTo('Contact') == 0)
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where ContactId = : idNom];
        else
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where LeadId = : idNom];
        
        Account Acc;
            Contact Contatto;
        Lead Lead;
            if(info == null)
                info = '';
            
            List < CustomCorso > customCorso = New List < CustomCorso > ();
    
            //        try  {
            System.debug('***DENTRO');
            //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)
    	String region, province, macroCat;
    
        if(objType.compareTo('Contact') == 0){
            	Contatto = [Select Id, AccountId, Name From Contact Where Id = : idNom];
            Acc = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c, Z_Provincia_sede_legale__c, Z_MacroCat__c From Account Where Id = : Contatto.AccountId];            
            // 12/06/18, EScudo: changed Region with Area/MacroArea
            //region = Acc.Z_Region__c;
            region = Acc.Z_MacroArea__c;
            province = Acc.Z_Provincia_sede_legale__c;
            macroCat = Acc.Z_MacroCat__c;
        } else {
            Lead = [Select Id, Name, Z_Area__c, State, Z_Macrocategoria__c From Lead Where Id = : idNom];          
            //region = Lead.Z_Region__c;
            region = Lead.Z_Area__c;
            province = Lead.State;
            macroCat = Lead.Z_Macrocategoria__c;
        }
    
            String whereCondition = ' WHERE StartDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Type = \'Corso di Formazione\'';
            if (region != '' && region != null)
                // 12/06/18, EScudo: changed Z_TargetRegion__c with Z_TargetArea__c
                //whereCondition = whereCondition + ' AND (Z_TargetRegion__c INCLUDES (\'' + region + '\') OR Z_TargetRegion__c = null)';
                whereCondition = whereCondition + ' AND (Z_TargetArea__c INCLUDES (\'' + region + '\') OR Z_TargetArea__c = null)';
    
            if (province != '' && province != null)
                whereCondition = whereCondition + ' AND (Z_TargetProvincia__c INCLUDES (\'' + province + '\') OR Z_TargetProvincia__c = null)';
    
            if (macroCat != '' && macroCat != null)
                whereCondition = whereCondition + ' AND (Z_TargetMacrocategoria__c INCLUDES (\'' + macroCat + '\')  OR Z_TargetMacrocategoria__c = null)';
            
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
        
        System.debug(customCorso);
        return JSON.serialize(customCorso);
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

    @AuraEnabled
    public static Map<String,String> saveInv(String cCorso, String idNom, String objType, String email, String cellulare) {
        Boolean portalUser = false;
        if(email != null){
            if(objType.compareTo('Contact') == 0){
                Contact c = [SELECT Id,Email,Z_UtentePortale__c FROM Contact WHERE Id = :idNom];
                portalUser = c.Z_UtentePortale__c;
                c.Email = email;
                update c;
            } else {
                Lead l = [SELECT Id,Email,Z_UtentePortale__c FROM Lead WHERE Id = :idNom];
                portalUser = l.Z_UtentePortale__c;
                l.Email = email;
                update l;
            }
        } else{
            if(objType.compareTo('Contact') == 0){
                Contact c = [SELECT Id,Email,Z_UtentePortale__c FROM Contact WHERE Id = :idNom];
                portalUser = c.Z_UtentePortale__c;
            } else {
                Lead l = [SELECT Id,Email,Z_UtentePortale__c FROM Lead WHERE Id = :idNom];
                portalUser = l.Z_UtentePortale__c;
            }
        }
        
        System.debug('IscrizioneCorsi.apxc - Save Inv');
        CustomCorso cc = (CustomCorso)JSON.deserialize(cCorso, CustomCorso.class);
        Map<String,String> result = new Map<String,String>();
        System.debug('IscrizioneCorsi.apxc - Save Inv - Custom Corso: ' + cc);
        String corso = cc.corso.Name;
        /*String email;
        Contact nominativo = new Contact();
        Lead lead = new Lead();
        //Boolean isError = false;
        if(objType.compareTo('Contact') == 0){
        	nominativo = [Select Id, Name, AccountId, Z_Region__c, Email From Contact Where Id = : idNom];
            email = nominativo.Email;
        } else{
            lead = [Select Id, Name, Email From Lead Where Id = : idNom];
            email = lead.Email;
        }*/
        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già invitato / iscritto
        //if (cc.corso.Z_CF_Selezionato__c && cc.invitato) {
        if (cc.invitato) {
            result.put('errorMessage','Non è possibile selezionare il corso ' + corso + ' perché il nominativo risulta già invitato!');
        	return result;
        }
        //if (cc.corso.Z_CF_Selezionato__c && cc.selezionato) {
        if (cc.selezionato) {
            result.put('errorMessage','Non è possibile invitare il nominativo al corso ' + corso + ' perché risulta già iscritto!');
        	return result;
        }

        // Verifico che l'utente abbia un indirizzo di posta
        if ((email == '' || email == null || email == Cost.EMAIL_DEFAULT) && !PortalUser) {
            result.put('errorMessage','Non è possibile invitare il nominativo al corso ' + corso + ' perché non ha un indirizzo email!');
        	return result;
        }

        // Verifico che non siano state chiuse le iscrizioni al corso
        if (verificaChiusura(cc.corso.Id)) {
            result.put('errorMessage','Non è possibile invitare il nominativo al corso ' + corso + ' perché sono state chiuse le iscrizioni!');
        	return result;
        }
        
        List<CampaignMember> lCorsiSel = new List<CampaignMember>();
        CampaignMember corsoSel = new CampaignMember();
        corsoSel.CampaignId = cc.corso.Id;
        if(objType.compareTo('Contact') == 0)
        	corsoSel.ContactId = idNom;
        else
            corsoSel.LeadId = idNom;
            
        corsoSel.Status			= Cost.STATO_INVITATO;
        corsoSel.EmailEventi__c	= email;		// Ticket 00024268 - Pulsanti invito nominativi/lead
        corsoSel.CellEventi__c	= cellulare;	// Ticket 00024268 - Pulsanti invito nominativi/lead
        lCorsiSel.add(corsoSel);
            
            // Se ho selezionato nuovi corsi li vado ad aggiornare
        if(!lCorsiSel.isEmpty()) {
        	try {
            	insert lCorsiSel;                    
            } catch(Exception e) {
                System.debug('IscrizioneCorsi - Exception during CM insert: ' + e.getMessage());
            	result.put('errorMessage',e.getMessage());
        		return result;
            }
        }
        
        List < CampaignMember > lCorsiSelezionati = new List < CampaignMember > ();
        if(objType.compareTo('Contact') == 0)
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where ContactId = : idNom];
        else
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where LeadId = : idNom];
        Campaign c = [Select Z_CF_Selezionato__c, Z_CF_MaxPart__c, Z_CF_Localita__c, Z_CF_DataInizioIscri__c, Z_CF_DataFineIscr__c,
                Name, StartDate, EndDate, NumberOfContacts, Z_CF_Durata_Corso__c, Z_CF_Posti_Disponibili__c, Type, Z_CF_Chiusura_Forzata__c,
                Z_CF_Provincia__c From Campaign Where Id = :cc.corso.Id];
        
        result.put('message','Il nominativo è stato invitato al corso ' + corso);
        result.put('newItem', JSON.serialize(getCustomCorso(lCorsiSelezionati,c)));
        return result;
    }
    
    public static Boolean verificaChiusura(String idCamp) {
        Boolean ret = false;
        List<Campaign> lc = [Select Id, Name, Z_CF_Chiusura_Forzata__c From Campaign Where Id = :idCamp and Z_CF_Chiusura_Forzata__c = true];     
        if(!lc.isEmpty())
            ret = true;
        return ret;    
    }

    public class CustomCorso {
        public Boolean invitato {
            get;
            set;
        }
        public Boolean selezionato {
            get;
            set;
        }
        public Boolean pranzo {
            get;
            set;
        }
        public Campaign corso {
            get;
            set;
        }
        public CustomCorso(Boolean inv, Boolean sel, Boolean pra, Campaign c) {
            invitato = inv;
            selezionato = sel;
            pranzo = pra;
            corso = c;
        }
    }
}