/* Classe che gestisce l'iscrizione ai Corsi/Campagne dei Nominativi 
    Classe di test: Test_Corsi
*/
public class SelezionePromo {

    public String                      	idNom;
    public String                      	corso {get; set;}
    public String						email {get; set;}
    public String                      	cellulare {get; set;} // Ticket 00024268 - Pulsanti invito nominativi/lead 
    public Boolean                     	isError {get; set;}
    public Boolean                     	isErrorCli {get; set;}
    public List<CustomPromo>           	customCorso {get; set;}
    public List<Campaign>              	lpromo {get; set;}
    public List<CampaignMember>        	lCorsiSelezionati {get; set;}
    public Contact                     	nominativo {get; set;}
    public Account                     	cliente {get; set;}
    
    public SelezionePromo(ApexPages.StandardController controller) {
    	
        try{
        	idNom = ApexPages.currentPage().getParameters().get('idNom');
        	nominativo = [Select Id, Name, AccountId, Z_UtentePortale__c, Email, MobilePhone
        					From Contact
        					Where Id = :idNom];
        } catch(exception e){
            Contact temp = (Contact)controller.getRecord();
			idNom = temp.id;
        	nominativo = [Select Id, Name, AccountId, Z_UtentePortale__c, Email, MobilePhone
        					From Contact
        					Where Id = :idNom];
        }
        
        email		= nominativo.Email;
        cellulare	= nominativo.MobilePhone;
        
        cliente = [Select Id, Name, Z_IDCliente__c, Z_Region__c
        			From Account
        			Where Id = :nominativo.AccountId];
        	
        // 12/06/18, EScudo: changed Z_region_Utente__c with Z_Area__c		
        User u 	= [Select Id, Name, Alias, Profile.Name, Z_Area__c //Z_region_Utente__c
        			From User
        			Where Id = :UserInfo.GetUserId()];
        
        isError 	= false;
        isErrorCli 	= false;
        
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
    
    public PageReference saveInv() {
        // INIZIO - Ticket 00024268 - Pulsanti invito nominativi/lead
        /*
        try {
            nominativo.Email = email;
            update nominativo;
        } catch(Exception e){
            System.debug('SelezionePromo.apxc - saveInv - Error during email update: ' + e.getMessage());
            SystemMessage.messageError(e);
            isError = true;
            return null;
        }
        */
        // FINE - Ticket 00024268 - Pulsanti invito nominativi/lead 
        
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            SystemMessage.messageWarning('Occorre cercare almeno una promozione!');
            isError = true;
            return null;
        } else {
            if(customCorso!=null) {
                Boolean found = false;
                for(CustomPromo cc: customCorso) {
                    if(cc.promo.Z_CF_Selezionato__c) {
                        found = true;
                        break;
                    }
                }
                if(!found) {
                    SystemMessage.messageWarning('Occorre selezionare almeno una promozione!');
                    isError = true;
                    return null;                
                } else {                   
                    for(CustomPromo cc: customCorso) {                    
                        
                        // Verifico che non siano stati selezionati dei corsi a cui l'utente risulta essere già invitato / iscritto
                        if(cc.promo.Z_CF_Selezionato__c && cc.invitato) {
                            String promo = cc.promo.Name;
                            SystemMessage.messageWarning('Non è possibile selezionare la promozione '+promo+' perché il nominativo risulta già invitato!');
                            isError = true;
                            return null;
                        }
						/*if(cc.promo.Z_CF_Selezionato__c) {
                            String promo = cc.promo.Name;
                            ApexPages.Message m = new ApexPages.Message(ApexPages.Severity.WARNING,'Non è possibile invitare il nominativo la promozione '+promo+' perché risulta già iscritto!');
                            ApexPages.addMessage(m);
                            isError = true;
                            return null;
                        }*/
                        
                        // Verifico che l'utente abbia un indirizzo di posta
                        //if(nominativo.Email == '' || nominativo.Email == null || nominativo.Email == Cost.EMAIL_DEFAULT) {  Ticket 00024268 - Pulsanti invito nominativi/lead 
                        if(email == '' || email == null || email == Cost.EMAIL_DEFAULT) { // Ticket 00024268 - Pulsanti invito nominativi/lead
                            String promo = cc.promo.Name;
                            SystemMessage.messageWarning('Non è possibile invitare il nominativo la promozione '+promo+' perché non ha un indirizzo email!');
                            isError = true;
                            return null;
                        }
                        
                        // Verifico che non siano state chiuse le iscrizioni alla promozione
                        if(cc.promo.Z_CF_Selezionato__c) {
                            if(verificaChiusura(cc.promo.Id)) {
                                String promo = cc.promo.Name;
                                findPromo();
                                SystemMessage.messageWarning('Non è possibile invitare il nominativo la prmomzione '+promo+' perché sono state chiuse le iscrizioni!');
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
            for(CustomPromo cc: customCorso) {
                if(cc.promo.Z_CF_Selezionato__c) {
                    CampaignMember promoSel = new CampaignMember();
                    promoSel.CampaignId			= cc.promo.Id;
                    promoSel.ContactId			= idNom;
                    promoSel.Status				= Cost.STATO_INVITATO;
                    promoSel.EmailEventi__c		= email; // Ticket 00024268 - Pulsanti invito nominativi/lead
                    promoSel.CellEventi__c		= cellulare; // Ticket 00024268 - Pulsanti invito nominativi/lead
                    lCorsiSel.add(promoSel);
                }
            }
            // Se ho selezionato nuove promozioni le vado ad aggiornare e ricarico la pagina
            if(!lCorsiSel.isEmpty()) {
                try {
                    insert lCorsiSel;
                    findPromo();
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Promozioni', e);
                }
            }
        }
        return null;
  
    }

    public PageReference annulla() {
    	System.debug('SelezionePromo.apxc - annulla');
        // Segnalo errori
        if(lCorsiSelezionati==null) {
            SystemMessage.messageWarning('Occorre cercare almeno una promozione!');
            isError = true;
            return null;
        } else {
            if(customCorso!=null) {
                Boolean found = false;
                for(CustomPromo cc: customCorso) {
                    if(cc.promo.Z_CF_Selezionato__c) {
                        found = true;
                        break;
                    }
                }
                if(!found) {
                    SystemMessage.messageWarning('Occorre selezionare almeno una promozione!');
                    isError = true;
                    return null;
                } else {
                    // Verifico che non siano state selezionate delle promozioni a cui l'utente risulta già non essere invitato
                    for(CustomPromo cc: customCorso) {
                        if(cc.promo.Z_CF_Selezionato__c) {
                        	if(!cc.invitato) {
                                String promo = cc.promo.Name; 
                                SystemMessage.messageWarning('Non è possibile annullare l\'invito alla promozione '+promo+' perché non risultate invitati!');
                                isError = true; 
                                return null;
                            }
                        }
                    }
                }
            }
        }
        if(customCorso!=null) {
            // Cerco le promozioni a cui annullare l'invito/iscrizione/pranzo
            List<CampaignMember> lpromoSel = new List<CampaignMember>();
            lpromo = new List<Campaign>();
            for(CustomPromo cc: customCorso) {
                if(cc.promo.Z_CF_Selezionato__c) {
                    Campaign co = new Campaign();
                    co.Id = cc.promo.Id;
                    lpromo.add(co);
                }
            }
            lpromoSel = [Select Id, ContactId, CampaignId
            			From CampaignMember
            			Where CampaignId IN :lpromo and
            					ContactId = :idNom];
            
            // Vado a cancellare il nominativo dalla CampaignMember della promozione selezionata e ricarico la pagina
            if(!lpromoSel.isEmpty()) {
                try {
                    delete lpromoSel;
                    findPromo();
                } catch(Exception e) {
                    return SystemMessage.controllerError('Salvataggio Corsi', e);
                }
            }
        }
    
    
        return null;
    }
    
    public PageReference findPromo(){
        System.debug('IscrizionePromo - Start');
        Account Acc;
        Contact Contatto;
        String info = corso;
        if(info == null)
            info = '';
        //         List<CampOnAcc> 	listCM;
        //List < Camp > listCamp = new List < Camp > ();
        List < CustomPromo > customPromo = New List < CustomPromo > ();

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

        // 28/09/2016 - Rotatori - whereCondition	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente 
        // PER LA SOLA CONDIZIONE	Acc.Z_MacroCat__c != '' && Acc.Z_MacroCat__c != null 	(TERZO IF)
        // deve essere in Stato Trattativa (StageName) "Chiusa"

        String whereCondition = ' WHERE Z_Template_Promo_TO__c <> null AND Z_Template_Promo_TO__r.StageName = \'Chiusa\' and EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Status = \'Aperta\' and Type = \'Promozione\'';
        // 12/06/18, EScudo: changed Region with MacroArea and Z_TargetRegion__c with Z_TargetArea__c
        //if (Acc.Z_Region__c != '' && Acc.Z_Region__c != null)
        //    whereCondition = whereCondition + ' AND (Z_TargetRegion__c INCLUDES (\'' + Acc.Z_Region__c + '\') OR Z_TargetRegion__c = null)';
        if (Acc.Z_MacroArea__c != '' && Acc.Z_MacroArea__c != null)
            whereCondition = whereCondition + ' AND (Z_TargetArea__c INCLUDES (\'' + Acc.Z_MacroArea__c + '\') OR Z_TargetArea__c = null)';

        if (Acc.Z_Provincia_sede_legale__c != '' && Acc.Z_Provincia_sede_legale__c != null)
            whereCondition = whereCondition + ' AND (Z_TargetProvincia__c INCLUDES (\'' + Acc.Z_Provincia_sede_legale__c + '\') OR Z_TargetProvincia__c = null)';

        if (Acc.Z_MacroCat__c != '' && Acc.Z_MacroCat__c != null)
            whereCondition = whereCondition + ' AND (Z_TargetMacrocategoria__c INCLUDES (\'' + Acc.Z_MacroCat__c + '\')  OR Z_TargetMacrocategoria__c = null)';
        
        whereCondition = whereCondition + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');

        // 28/09/2016 - Rotatori - whereCondition1	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente) 
        // deve essere in Stato Trattativa (StageName) "Chiusa"
        String whereCondition1 = ' WHERE Z_Template_Promo_TO__c <> null and EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Tutti\' and Campaign.Z_Template_Promo_TO__r.StageName = \'Chiusa\' and Status = \'Aperta\' and Type = \'Promozione\''  + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');

        System.debug('***Query Where Condition : ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition);
        System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition1);
        System.debug('***DENTRO_3');
        //List<CampaignMember> listCampMemb = [select Campaign.Name,Campaign.Status,CompanyOrAccount,Contact.LastName,Contact.FirstName From CampaignMember Where Contact.AccountId = :sc.getId()];

        // 28/09/2016 - Rotatori - map1	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente) 
        // deve essere in Stato Trattativa (StageName) "Chiusa"
        
        info = '%' + info + '%';

        Map < ID, CampaignMember > map1 = new Map <ID, CampaignMember> ([select Id, Status, Campaign.Id, Campaign.Name, Campaign.NumberOfContacts,
        																		Campaign.Z_CF_Localita__c, Campaign.Z_CF_Chiusura_Forzata__c,
        																		Campaign.Z_CF_MaxPart__c, Campaign.Status, Campaign.Description,
        																		Campaign.StartDate, Campaign.EndDate, Campaign.Z_Tipo_Promozione__c,
        																		Campaign.Z_CF_Selezionato__c, CompanyOrAccount,
        																		Contact.LastName, Contact.FirstName
															            From CampaignMember Where
															            Campaign.Status = 'Aperta'
															            and Campaign.Z_Template_Promo_TO__c <> null 
															            and Campaign.Z_Template_Promo_TO__r.StageName = 'Chiusa'
															            and Campaign.Type = 'Promozione'
															            AND Contact.AccountId = : Contatto.accountId
															            AND Campaign.Name LIKE :info ORDER BY Status
															        ]);
															        
        /************
        List<CampaignMember> members=[select Id,Status,CampaignId,Campaign.Id,Campaign.Name,Campaign.Status,CompanyOrAccount,Contact.LastName,Contact.FirstName 
                                       From CampaignMember Where 
                                       Campaign.Status = 'Aperta' and Campaign.Z_Template_Promo_TO__c <> null and 
                                       Campaign.Z_Template_Promo_TO__r.StageName = 'Chiusa' and Campaign.Type = 'Promozione' AND 
                                       Contact.AccountId = :accId];
        *******************/

        Map < ID, sObject > map2 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c,Z_CF_Selezionato__c,NumberOfContacts,Z_CF_Chiusura_Forzata__c,Z_CF_Localita__c,Z_CF_MaxPart__c  from Campaign' + whereCondition1));
        Map < ID, sObject > map3 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c,Z_CF_Selezionato__c,NumberOfContacts,Z_CF_Chiusura_Forzata__c,Z_CF_Localita__c,Z_CF_MaxPart__c  from Campaign' + whereCondition));
        //TODO: Data di validità, tipo campagna, invitato non invitato. descrizione solo se c'è.

        System.debug('***Query Where Condition : ' + 'Select Id,Status,Name from Campaign' + whereCondition);
        System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name from Campaign' + whereCondition1);

        Set < Id > set1 = new Set < Id > ();
        Set < Id > set2 = new Set < Id > ();
        Set < Id > set3 = new Set < Id > ();

        /*************MEMBRI**********/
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
        customCorso = customPromo;
        return null;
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
}