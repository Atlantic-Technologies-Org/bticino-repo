// Daniele Tecci 22/11/2016

public without sharing class IscrizionePromo {
    @AuraEnabled
    public static Map < String, String > getContactInfo(String contactId) {

        Map < String, String > nom = new Map < String, String > ();
        Contact nominativo = [Select AccountId, Name, Z_UtentePortale__c, Email, MobilePhone From Contact Where Id = : contactId];
        Account cliente = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c From Account Where Id = : nominativo.AccountId];
        User u = [Select Id, Name, Z_Area__c, Alias, Profile.Name From User Where Id = : UserInfo.GetUserId()];
        if (u.Alias != 'DSI' && !u.Profile.Name.contains('FOR') && !u.Profile.Name.contains('Amministratore')) {
            if (u.Profile.Name.contains('FTC')) {
                // 12/06/18, EScudo: changed Region with MacroArea
                //if (cliente.Z_Region__c != u.Z_region_Utente__c.substring(1)) {
                if (cliente.Z_MacroArea__c != u.Z_Area__c) {
                    nom.put('errorMessage', 'Potete iscrivere ai Corsi di Formazione solo i nominativi dei clienti della vostra Area di appartenenza!');
                    return nom;
                }
            } else {
                nom.put('errorMessage', 'Non avete i privilegi per eseguire questa operazione!');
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
        System.debug('getLeadInfo - leadId: ' + leadId);
        
        Map<String,String> nom = new Map<String,String>();
        Lead lead = [Select Name, Z_Area__c, Z_UtentePortale__c, Company, Email, MobilePhone From Lead Where Id = :leadId];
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
        nom.put('contactCell', lead.MobilePhone);
        nom.put('contactName', lead.Name);
        nom.put('accountName', lead.Company);
        nom.put('showEmail', (lead.Z_UtentePortale__c) ? 'hide' : 'show');
        return nom;
    }
    
    //method to get promozioni
    @AuraEnabled
    public static String getPromozioni(String info, ID idNom, String objType) {

        System.debug('IscrizionePromo - Start');
        Account Acc;
        Contact Contatto;
        Lead Lead;
        String region, province, macroCat;
        //         List<CampOnAcc> 	listCM;
        //List < Camp > listCamp = new List < Camp > ();
        List < CustomPromo > customPromo = New List < CustomPromo > ();

        List < CampaignMember > lCorsiSelezionati = new List < CampaignMember > ();
        
        System.debug('IscrizionePromo - 1');
        if(objType.compareTo('Contact') == 0)
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where ContactId = : idNom];
        else
            lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where LeadId = : idNom];
        
        System.debug('IscrizionePromo - 2');
        if(info == null)
        	info = '';
        
        //        try  {
        System.debug('***DENTRO');
        //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)

		
        if(objType.compareTo('Contact') == 0){
            Contatto = [Select Id, AccountId, Name From Contact Where Id = : idNom];
            Acc = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c, Z_Provincia_sede_legale__c, Z_MacroCat__c 
                    From Account Where Id = : Contatto.AccountId];
        	// 12/06/18, EScudo: changed Region with MacroArea
            //region = Acc.Z_Region__c;
            region = Acc.Z_MacroArea__c;
            province = Acc.Z_Provincia_sede_legale__c;
            macroCat = Acc.Z_MacroCat__c;
        } else {
            Lead = [Select Id, Name, Z_Area__c, State, Z_Macrocategoria__c From Lead Where Id = : idNom];
            // 12/06/18, EScudo: changed Region with Area
            //region = Lead.Z_Region__c;
            region = Lead.Z_Area__c;
            province = Lead.State;
            macroCat = Lead.Z_Macrocategoria__c;
        }

        // 28/09/2016 - Rotatori - whereCondition	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente 
        // PER LA SOLA CONDIZIONE	Acc.Z_MacroCat__c != '' && Acc.Z_MacroCat__c != null 	(TERZO IF)
        // deve essere in Stato Trattativa (StageName) "Chiusa"

        String whereCondition = ' WHERE Template_Promo_TO__c <> null AND Template_Promo_TO__r.Fase__c = \'' + Cost.TRATTATIVA_CHIUSA + '\' and EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Status = \'Aperta\' and Type = \'Promozione\'';
        if (region != '' && region != null)
        // 12/06/18, EScudo: changed Z_TargetRegion__c with Z_TargetArea__c
            //whereCondition = whereCondition + ' AND (Z_TargetRegion__c INCLUDES (\'' + region + '\') OR Z_TargetRegion__c = null)';
            whereCondition = whereCondition + ' AND (Z_TargetArea__c INCLUDES (\'' + region + '\') OR Z_TargetArea__c = null)';

        if (province != '' && province != null)
            whereCondition = whereCondition + ' AND (Z_TargetProvincia__c INCLUDES (\'' + province + '\') OR Z_TargetProvincia__c = null)';

        if (macroCat != '' && macroCat != null)
            whereCondition = whereCondition + ' AND (Z_TargetMacrocategoria__c INCLUDES (\'' + macroCat + '\')  OR Z_TargetMacrocategoria__c = null)';
        
        whereCondition = whereCondition + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');

        // 28/09/2016 - Rotatori - whereCondition1	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente) 
        // deve essere in Stato Trattativa (StageName) "Chiusa"
        String whereCondition1 = ' WHERE Template_Promo_TO__c <> null and EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Tutti\' and Campaign.Template_Promo_TO__r.Fase__c = \'' + Cost.TRATTATIVA_CHIUSA + '\' and Status = \'Aperta\' and Type = \'Promozione\''  + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');

        System.debug('***Query Where Condition : ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition);
        System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition1);
        System.debug('***DENTRO_3');
        //List<CampaignMember> listCampMemb = [select Campaign.Name,Campaign.Status,CompanyOrAccount,Contact.LastName,Contact.FirstName From CampaignMember Where Contact.AccountId = :sc.getId()];

        // 28/09/2016 - Rotatori - map1	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente) 
        // deve essere in Stato Trattativa (StageName) "Chiusa"
        
        info = '%' + info + '%';
        
        
        


        /************
                    List<CampaignMember> members=[select Id,Status,CampaignId,Campaign.Id,Campaign.Name,Campaign.Status,CompanyOrAccount,Contact.LastName,Contact.FirstName 
                                                                               From CampaignMember Where 
                                                                               Campaign.Status = 'Aperta' and Campaign.Template_Promo_TO__c <> null and 
                                                                               Campaign.Template_Promo_TO__r.StageName = 'Chiusa' and Campaign.Type = 'Promozione' AND 
                                                                               Contact.AccountId = :accId];
        *******************/

        Map < ID, sObject > map2 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c from Campaign' + whereCondition1));
        Map < ID, sObject > map3 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c from Campaign' + whereCondition));
        //TODO: Data di validità, tipo campagna, invitato non invitato. descrizione solo se c'è.

        System.debug('***Query Where Condition : ' + 'Select Id,Status,Name from Campaign' + whereCondition);
        System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name from Campaign' + whereCondition1);

        Set < Id > set1 = new Set < Id > ();
        Set < Id > set2 = new Set < Id > ();
        Set < Id > set3 = new Set < Id > ();

        /*************MEMBRI**********/
        
        if(objType.compareTo('Contact') == 0){
            Map < ID, CampaignMember > map1 = new Map <ID, CampaignMember> ([select Id, Status, Campaign.Id, Campaign.Name, Campaign.Status, Campaign.Description, Campaign.StartDate, Campaign.EndDate, Campaign.Z_Tipo_Promozione__c, CompanyOrAccount, Contact.LastName, Contact.FirstName
                From CampaignMember Where
                Campaign.Status = 'Aperta'
                and Campaign.Template_Promo_TO__c <> null and
                Campaign.Template_Promo_TO__r.Fase__c =: '\'' + Cost.TRATTATIVA_CHIUSA + '\''
                and Campaign.Type = 'Promozione'
                AND Contact.AccountId = : Contatto.accountId
                AND Campaign.Name LIKE :info ORDER BY Status
            ]);
            
            if (map1.size() > 0) //	Tutte le campagne Attive con Membro legato ad Account
            {
                for (CampaignMember lcm1: map1.values()) { //Tutte le campagne attive con Membro legato all'Account 
                    System.debug('---- lcm1 Campaignid ' + lcm1.Campaign.Id);
                    if (!set1.contains(lcm1.Campaign.Id)) {
                        //listCamp.add(new Camp(lcm1.Campaign,Acc,Contatto,lcm1.status==cost.Stato_MembroCampagna_Acquistato));
                        customPromo.add(getCustomPromo(lCorsiSelezionati, lcm1.Campaign));
                    }
                    set1.add(lcm1.Campaign.Id);
                }
            }
        }
        //System.debug('***map1 CampaignMobile ' + listCamp);

        if (map3.size() > 0) //	Tutte le campagne Attive con i filtri per Target Criteri se presenti
        {
            System.debug('IscrizionePromo.apxc - map3 > 0');
            for (sObject lcm3: map3.values()) {
                System.debug('IscrizionePromo.apxc - map3 > 0');
                if (!set1.contains((Id) lcm3.get('Id'))) {
                    System.debug('IscrizionePromo.apxc - map3 > 0');
                    set3.add((Id) lcm3.get('Id'));
                    //listCamp.add(new Camp((Campaign)lcm3,Acc,Contatto,false));
                    customPromo.add(getCustomPromo(lCorsiSelezionati, (Campaign) lcm3));
                }
            }
        }

        //System.debug('***map3 MobileCamp ' + listCamp);

        if (map2.size() > 0) //	Tutte le campagne Attive 
        {
            for (sObject lcm2: map2.values()) {
                if (!set1.contains((Id) lcm2.get('Id')) && !set3.contains((Id) lcm2.get('Id'))) {
                    set2.add((Id) lcm2.get('Id'));
                    //listCamp.add(new Camp((Campaign)lcm2,Acc,Contatto,false));
                    customPromo.add(getCustomPromo(lCorsiSelezionati, (Campaign) lcm2));
                } else {
                    System.debug('***Contenuto in set3' + lcm2.Id);
                }
            }
        }
        System.debug('IscrizionePromo.apxc - customPromo ' + JSON.serialize(customPromo));
        return JSON.serialize(customPromo);
    }

    public static CustomPromo getCustomPromo(List < CampaignMember > lCorsiSelezionati, Campaign c) {
        System.debug('IscrizionePromo.apxc - getCustomPromo - lCorsiSelezionati: ' + JSON.serialize(lCorsiSelezionati));
        System.debug('IscrizionePromo.apxc - getCustomPromo - Campaign: ' + JSON.serialize(c));
        if (!lCorsiSelezionati.isEmpty()) {
        	System.debug('IscrizionePromo.apxc - getCustomPromo - List Not Empty');
            Boolean invitato = false;
            for (CampaignMember cm: lCorsiSelezionati) {
        		System.debug('IscrizionePromo.apxc - getCustomPromo - CampaignMember: ' + JSON.serialize(cm));
                if (cm.CampaignId == c.Id) {
        			System.debug('IscrizionePromo.apxc - getCustomPromo - cm.CampaignId == c.Id');
                    if (cm.Status == Cost.STATO_INVITATO) {
        				System.debug('IscrizionePromo.apxc - getCustomPromo - cm.Status == Cost.STATO_INVITATO');
                        invitato = true;
                    }
                    break;
                }
            }
            return New CustomPromo(invitato, c);
        } else {
            return New CustomPromo(false, c);
        }
    }

    @AuraEnabled
    public static Map < String, String > saveInv(String cCorso, String idNom, String objType, String email, String cellulare) {
        System.debug('IscrizioneCorsi.apxc - Save Inv');
        System.debug('IscrizioneCorsi.apxc - Save Inv - Custom Corso: ' + cCorso);
        Boolean portalUser = false;
        if(email != null){
        	// INIZIO - Ticket 00024268 - Pulsanti invito nominativi/lead 
        	/*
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
            */
            // FINE - Ticket 00024268 - Pulsanti invito nominativi/lead 
        } else{
            if(objType.compareTo('Contact') == 0){
                Contact c = [SELECT Id,Email,Z_UtentePortale__c FROM Contact WHERE Id = :idNom];
                portalUser = c.Z_UtentePortale__c;
            } else {
                Lead l = [SELECT Id,Email,Z_UtentePortale__c FROM Lead WHERE Id = :idNom];
                portalUser = l.Z_UtentePortale__c;
            }
        }
        
        CustomPromo cc = (CustomPromo) JSON.deserialize(cCorso, CustomPromo.class);
        Map < String, String > result = new Map < String, String > ();
        String corso = cc.promo.Name;
        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già invitato / iscritto
        //if (cc.corso.Z_CF_Selezionato__c && cc.invitato) {
        System.debug('IscrizioneCorsi.apxc - 3');
        if (cc.invitato) {
            result.put('errorMessage', 'Non è possibile selezionare il corso ' + corso + ' perché il nominativo risulta già invitato!');
            return result;
        }

        // Verifico che l'utente abbia un indirizzo di posta
        if ((email == '' || email == null || email == Cost.EMAIL_DEFAULT) && !portalUser) {
            result.put('errorMessage', 'Non è possibile invitare il nominativo al corso ' + corso + ' perché non ha un indirizzo email!');
            return result;
        }

        // Verifico che non siano state chiuse le iscrizioni al corso
        if (verificaChiusura(cc.promo.Id)) {
            result.put('errorMessage', 'Non è possibile invitare il nominativo al corso ' + corso + ' perché sono state chiuse le iscrizioni!');
            return result;
        }

        List < CampaignMember > lCorsiSel = new List < CampaignMember > ();
        CampaignMember corsoSel = new CampaignMember();
        corsoSel.CampaignId = cc.promo.Id;
        if(objType.compareTo('Contact') == 0)
        	corsoSel.ContactId = idNom;
        else
            corsoSel.LeadId = idNom;
        
        corsoSel.Status			 = Cost.STATO_INVITATO;
        corsoSel.EmailEventi__c	 = email;		// Ticket 00024268 - Pulsanti invito nominativi/lead
        corsoSel.CellEventi__c	 = cellulare;	// Ticket 00024268 - Pulsanti invito nominativi/lead
        corsoSel.Z_EV_Origine__c = 'FTC';  
        lCorsiSel.add(corsoSel);

        // Se ho selezionato nuovi corsi li vado ad aggiornare
        if (!lCorsiSel.isEmpty()) {
            try {
                insert lCorsiSel;
            } catch (Exception e) {
                result.put('errorMessage', e.getMessage());
                return result;
            }
        }
        System.debug('IscrizioneCorsi.apxc - 10');

        List < CampaignMember > lCorsiSelezionati = new List < CampaignMember > ();
        Campaign c;
        if(objType.compareTo('Contact') == 0)
        	lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where ContactId = : idNom];
        else
            lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember Where LeadId = : idNom];
        try{
            c = [Select Z_CF_Selezionato__c, Z_CF_MaxPart__c, Z_CF_Localita__c, Z_CF_DataInizioIscri__c, Z_CF_DataFineIscr__c,
                Name, StartDate, EndDate, NumberOfContacts, Z_CF_Durata_Corso__c, Z_CF_Posti_Disponibili__c, Type, Z_CF_Chiusura_Forzata__c,
                Z_CF_Provincia__c From Campaign Where Id = : cc.promo.Id
            ];
        } catch(Exception e){
            result.put('errorMessage', 'Promozione non trovata.');
            return result;
        }
        

        result.put('message', 'Il nominativo è stato invitato al corso ' + corso);
        result.put('newItem', JSON.serialize(getCustomPromo(lCorsiSelezionati, c)));
        return result;
    }

    public static Boolean verificaChiusura(String idCamp) {
        Boolean ret = false;
        List < Campaign > lc = [Select Id, Name, Z_CF_Chiusura_Forzata__c From Campaign Where Id = : idCamp and Z_CF_Chiusura_Forzata__c = true];
        if (!lc.isEmpty())
            ret = true;
        return ret;
    }

    public class CustomPromo {
        public Boolean invitato {
            get;
            set;
        }
        public Campaign promo {
            get;
            set;
        }
        public CustomPromo(Boolean inv, Campaign c) {
            invitato = inv;
            promo = c;
        }
    }
    /*public class Camp {
        public Campaign objCamp {
            get;
            set;
        }
        public boolean hasMember {
            get;
            set;
        }
        Account Acc {
            get;
            set;
        }
        Contact Contatto {
            get;
            set;
        }
        public Camp(Campaign camp, Account a, Contact c, boolean flag) {
            objCamp = camp;
            hasMember = flag;
            Acc = a;
            Contatto = c;
        }
    }*/
}