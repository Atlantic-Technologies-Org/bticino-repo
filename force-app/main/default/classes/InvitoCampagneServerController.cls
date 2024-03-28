/**
*	Autore:			-
*	Data creazione:	-
*	Descrizione:	controllore componente Lightning per invito nominativi
*					per eventi BT
*
*	Classi di test:	Test_InvioInvitiPromozioni
*
**/
public class InvitoCampagneServerController {
	
	@AuraEnabled
    public static Map < String, String > getContactInfo(String contactId) {

        Map < String, String > nom = new Map < String, String > ();
        Contact nominativo = [Select	AccountId, Name, FirstName, LastName, Email, MobilePhone
        						From	Contact
        						Where	Id = : contactId];
        						
        Account cliente = [Select	Id, Name, Z_IDCliente__c, Z_MacroArea__c
        					From	Account
        					Where	Id = : nominativo.AccountId];
        					
        User u = [Select	Id, Name, Z_Area__c, Alias, Profile.Name
        			From	User
        			Where	Id = : UserInfo.GetUserId()];

        UserPermission__c UserPerm = UserPermission__c.getInstance();
        if(!UserPerm.Abilita_Invito_Membri_Campagna__c){
            nom.put('errorMessage', 'Non avete i privilegi per eseguire questa operazione!');
                return nom;
        }
        
        Schema.DescribeFieldResult fieldResult = Campaign.Type.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		Map<String, String> picklistValues = new Map<String, String>();
		
        for( Schema.PicklistEntry f : ple){
            picklistValues.put( f.getvalue(), f.getLabel() );
            System.debug('campaign type - Value ' + f.getvalue()); 
            System.debug('campaign type - Label ' + f.getLabel());
        }
		String serializedPicklistValues = JSON.serialize(picklistValues);
    
        nom.put('contactName', nominativo.Name);
        nom.put('contactEmail', nominativo.Email);
        nom.put('contactCell', nominativo.MobilePhone); // Ticket 00024268 - Pulsanti invito nominativi/lead
        nom.put('accountName', cliente.Name);
        nom.put('picklistValues', serializedPicklistValues);
        return nom;
    }

    //method to get promozioni
    @AuraEnabled
    public static String getPromozioni(String info, String type, ID idNom) {
        System.debug('IscrizionePromo - Start');
        System.debug('§§§§§§type: '+type);
        Account Acc;
        Contact Contatto;

        List < CustomPromo > customPromo = New List < CustomPromo > ();

        List < CampaignMember > lCorsiSelezionati = new List < CampaignMember > ();
        lCorsiSelezionati = [Select Id, ContactId, LeadId, CampaignId, Status, Z_Presenza_a_pranzo__c, 
                             Z_EV_InvitatoDa__c, Z_EV_InvitatoDa__r.Name, Z_NumeroInviti__c  
                             From CampaignMember Where ContactId = : idNom];
        System.debug('***DENTRO');
        //Creazione Where Condition per presenza Criteri sse popolati (Z_TargetRegion__c,Z_TargetProvincia__c,Z_TargetMacrocategoria__c)

        Contatto = [Select Id, AccountId, Name From Contact Where Id = : idNom];
        Acc = [Select Id, Name, Z_IDCliente__c, Z_MacroArea__c, Z_Provincia_sede_legale__c, Z_MacroCat__c 
                From Account Where Id = : Contatto.AccountId];
		system.debug('§§§Acc: '+Acc);
        // 28/09/2016 - Rotatori - whereCondition	-	Aggiunta condizione che il Template Promo, oltre a esistere (condizione già presente 
        // PER LA SOLA CONDIZIONE	Acc.Z_MacroCat__c != '' && Acc.Z_MacroCat__c != null 	(TERZO IF)
        // deve essere in Stato Trattativa (StageName) "Chiusa"

        String whereCondition = ' WHERE  EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Criteri\' and Status = \'Aperta\' ';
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
        String whereCondition1 = ' Where EndDate >= TODAY AND Id != null AND Z_TargetTipo__c =\'Tutti\' and Status = \'Aperta\' ';
		whereCondition1 = whereCondition1 + ((info.compareTo('') != 0) ? ' AND Name LIKE \'%' + info + '%\'' : '');
        if(!String.isBlank(Type)){
            whereCondition = whereCondition + ' And Type =: Type';
            whereCondition1 = whereCondition1 + ' And Type =: Type';
        }
        whereCondition += ' And Z_NomeEmailTemplate__c != null ';
        whereCondition1 += ' And Z_NomeEmailTemplate__c != null ';
        System.debug('***Query Where Condition : ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition);
        System.debug('***Query Where Condition 1: ' + 'Select Id,Status,Name,Description from Campaign' + whereCondition1);
        
        info = '%' + info + '%';
		String queryCampaignMember = 'Select Id, Status, Z_NumeroInviti__c, Z_EV_InvitatoDa__c, ';
        queryCampaignMember += 'Campaign.Id, Campaign.Name, Campaign.Status, Campaign.Z_CF_Provincia__c, Campaign.EndDate, ';
        queryCampaignMember += 'Campaign.Z_CF_Location__c, Campaign.Description, Campaign.Z_CF_DataInizioIscri__c, Campaign.Z_CF_DataFineIscr__c, ';
        queryCampaignMember += 'Campaign.StartDate, Campaign.Z_Tipo_Promozione__c, CompanyOrAccount, Contact.LastName, Contact.FirstName '; 
        queryCampaignMember += 'From CampaignMember Where Campaign.Status = \'Aperta\' And ContactId = \''+ idNom +'\' ';
        queryCampaignMember += 'And Campaign.Name LIKE \'%' + info + '%\' And campaign.Z_NomeEmailTemplate__c != null ';
        queryCampaignMember += ' And campaign.Z_TargetTipo__c =\'Elenco Fisso\' ';
        if(!String.isBlank(Type))
            queryCampaignMember += 'And Type =: Type ';
        queryCampaignMember += 'Order By Status';
        List<sObject> campMembList = Database.query(queryCampaignMember);
        Map < ID, CampaignMember > map1 = new Map < ID, CampaignMember >();
        for(sObject cm: campMembList)
            map1.put(cm.Id, (CampaignMember)cm);

        system.debug('§§§map1: '+map1);

        Map < ID, sObject > map2 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c from Campaign' + whereCondition1));
        Map < ID, sObject > map3 = new Map < ID, sObject > (Database.query('Select Id,Status,Name,Description,StartDate,EndDate,Z_Tipo_Promozione__c from Campaign' + whereCondition));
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
        return JSON.serialize(customPromo);
    }

    public static CustomPromo getCustomPromo(List < CampaignMember > lCorsiSelezionati, Campaign c) {
        System.debug('IscrizionePromo.apxc - getCustomPromo - lCorsiSelezionati: ' + JSON.serialize(lCorsiSelezionati));
        System.debug('IscrizionePromo.apxc - getCustomPromo - Campaign: ' + JSON.serialize(c));
        if (!lCorsiSelezionati.isEmpty()) {
        	System.debug('IscrizionePromo.apxc - getCustomPromo - List Not Empty');
            Boolean invitato = false;
            Integer numInviti = 0;
            String invitatoDa = '';
            for (CampaignMember cm: lCorsiSelezionati) {
        		System.debug('IscrizionePromo.apxc - getCustomPromo - CampaignMember: ' + JSON.serialize(cm));
                if (cm.CampaignId == c.Id) {
        			System.debug('IscrizionePromo.apxc - getCustomPromo - cm.CampaignId == c.Id');
                    if (cm.Status == Cost.STATO_INVITATO) {
        				System.debug('IscrizionePromo.apxc - getCustomPromo - cm.Status == Cost.STATO_INVITATO');
                        invitato = true;
                    }
                    if(cm.Z_NumeroInviti__c != null)
                        numInviti = cm.Z_NumeroInviti__c.intValue();
                    if(cm.Z_EV_InvitatoDa__c != null)
                        invitatoDa = cm.Z_EV_InvitatoDa__r.Name;                        
                    break;
                }
            }
            system.debug('§§§getCustomPromo, numInviti: '+numInviti);
            return New CustomPromo(invitato, c, invitatoDa, numInviti );
        } 
        else{
            return New CustomPromo(false, c, '', null);
        }
    }

    @AuraEnabled
    public static Map < String, String > sendInv(String cCorsi, String idNom, String emailNom, String cellNom) {
    	
        //per gli errori, popola sempre la stessa string divisa da \n\r (in modo da visualizzare errori per tutte le campagne con errori)
        System.debug('IscrizioneCorsi.apxc - Save Inv ' + cCorsi);
        String errorMessage = '';
        List<CustomPromo> listaCampagne = (List<CustomPromo>) JSON.deserialize(cCorsi, List<CustomPromo>.class);
        system.debug('°°°listaCampagne: '+listaCampagne);
        
        Map < String, String > result = new Map < String, String > ();
        //result.put('test', 'test');
        Set<Id> idCampagne = new Set<Id>();
        Set<Id> idCampagneNoMembro = new Set<Id>(); //per queste inserisci membro campagna
        
        for(CustomPromo custPromo: listaCampagne){
        	
	        idCampagne.add(custPromo.promo.Id);
	    	idCampagneNoMembro.add(custPromo.promo.Id); //poi rimuovo
        }
        
        // String originalContactEmail = emailNom; Ticket 00024268 - Pulsanti invito nominativi/lead 
        Contact nominativo = [Select	Id, Name, AccountId, Email, MobilePhone  
								From	Contact
                      			Where	Id = : idNom];
                      
        system.debug('§§§nominativo: '+nominativo);
        List<CampaignMember> invitedContactsList = [Select Id, name, Status, campaignId, Z_EV_InvitatoDa__c,
        													Z_EV_DataUltimoInvito__c, Z_NumeroInviti__c
                                                    From	CampaignMember
                                                    Where	CampaignId In: idCampagne And
                                                    		ContactId =: idNom];
        
        for(CampaignMember cm: invitedContactsList){
            if(idCampagneNoMembro.contains(cm.campaignId))
            	idCampagneNoMembro.remove(cm.campaignId);
        }
        
        system.debug('çççidCampagne: '+idCampagne);
        system.debug('çççidCampagneNoMembro: '+idCampagneNoMembro);
        List<CampaignMember> membersToCreateList = new List<CampaignMember>();
        List<CampaignMember> membersToUpdateList = new List<CampaignMember>();
        
        //if email fails, rollback all DML
        Savepoint sp = Database.setSavepoint();
        
        List<Integer> rejectedNewMembers = new List<Integer>();
        List<Integer> rejectedExistingMembers = new List<Integer>();
        
        try{
        
	        for(Id campId: idCampagneNoMembro){
	            
	            CampaignMember	newMember	=	new CampaignMember(	campaignId				= campId,
																	ContactId				= idNom,
																	status					= Cost.STATO_INVITATO,
																	Z_NumeroInviti__c		= 1,
																	Z_EV_DataUltimoInvito__c= dateTime.now(),
																	Z_EV_InvitatoDa__c		= userInfo.getUserId(),
																	EmailEventi__c			= emailNom, // Ticket 00024268 - Pulsanti invito nominativi/lead 
																	CellEventi__c			= cellNom, // Ticket 00024268 - Pulsanti invito nominativi/lead 
                                                                    Z_EV_Origine__c         = 'FTC'
																	);
	        	
	            membersToCreateList.add(newMember);
	        }
	        
	        if(!membersToCreateList.isEmpty()){
	        	
	            system.debug('°°°°membersToCreateList: '+membersToCreateList);
	            try{
	                insert membersToCreateList;
	            }catch(DmlException exc){
	                for (Integer i = 0; i < exc.getNumDml(); i++) {
	                    // i record che finiscono qui non devono mandare mail!!!
	                    // poi popola ritorno con errormessage per ogni record in errore
	                    rejectedNewMembers.add(exc.getDmlIndex(i));
	                    membersToCreateList.remove(exc.getDmlIndex(i));//ho ora nell lista solo quelli non andati in errore.
	                    //popolo quindi il messaggio di errore da ritornare
	                    errorMessage += 'Errore durante l\'invio per la campagna '+membersToCreateList.get(exc.getDmlIndex(i)).Name +'\r\n';
	                    System.debug('errore durante l\'inserimento di un membro campagna:'+exc.getDmlMessage(i)); 
	                }
	            }
	        }
	        
	        system.debug('update su membri esisistenti: '+invitedContactsList);
	        
	        for(CampaignMember existMember: invitedContactsList){
	            existMember.Status						= Cost.STATO_INVITATO;
	            existMember.Z_NumeroInviti__c			= existMember.Z_NumeroInviti__c == null? 1 : existMember.Z_NumeroInviti__c+1;
	            existMember.Z_EV_DataUltimoInvito__c	= dateTime.now();
	        	existMember.Z_EV_InvitatoDa__c			= userInfo.getUserId();
	            existMember.EmailEventi__c				= emailNom; // Ticket 00024268 - Pulsanti invito nominativi/lead 
	            existMember.CellEventi__c				= cellNom; // Ticket 00024268 - Pulsanti invito nominativi/lead 
	        	
	            membersToUpdateList.add(existMember);
	        }
	        
	        system.debug('should be empty: '+membersToUpdateList);
	        
	        if(!membersToUpdateList.isEmpty()){
	            try{
	                update membersToUpdateList;
	            }catch(DmlException exc){
	                system.Debug('erore durante l\'update dei membri campagna! ');
	                for (Integer i = 0; i < exc.getNumDml(); i++) {
	                    // i record che finiscono qui non devono mandare mail!!!
	                    // poi popola ritorno con errormessage per ogni record in errore
	                    // rejectedExistingMembers.add(exc.getDmlIndex(i));
	                    membersToUpdateList.remove(exc.getDmlIndex(i));
	                    //popolo quindi il messaggio di errore da ritornare
	                    errorMessage += 'Errore durante l\'invio per la campagna '+membersToCreateList.get(exc.getDmlIndex(i)).Name +'\r\n';
	                    System.debug('errore durante l\'update di un membro campagna:'+exc.getDmlMessage(i)); 
	                }
	            }
	        }
	        
	        system.debug('completati insert/update su campaignMember');
	        
	        Set<Id> finalCampaignsIds = new Set<Id>();
	        
	        system.debug('membersToCreateList: '+membersToCreateList);
	        
	        for(campaignMember campMemb: membersToCreateList)
	            finalCampaignsIds.add(campMemb.campaignId);
	            
	        for(campaignMember campMemb: membersToUpdateList)
	            finalCampaignsIds.add(campMemb.campaignId);
	        
	        //result.put('errorMessage', errorMessage);
	        system.debug('errorMessage: '+errorMessage);
	        if(finalCampaignsIds.isEmpty()){
	            result.put('errorMessage', errorMessage);  //tutto è andato in errore
	            return result;
	        }
	        
	        /* Ticket 00024268 - Pulsanti invito nominativi/lead
	        if(originalContactEmail != nominativo.Email){ //aggiorno la mail sul contatto prima di invio mail se settata diversa
	            nominativo.Email = originalContactEmail;
	            try{
	                update nominativo;
	            }catch(exception exc){
	                system.debug('errore durante update del nominativo: '+exc);
	            }
	        } */
	        
	        List<Campaign> allCampaignsForEmail = [Select	id, name, Z_NomeEmailTemplate__c
					        						From	Campaign
					        						where	Id In: finalCampaignsIds order by name];
	        
	        Set<String> allEmailTemplateNames = new Set<String>();
	        if(allCampaignsForEmail.isEmpty()){
	            result.put('errorMessage', 'System error occurred');  //tutto è andato in errore
	            return result;
	        }
	        
	        for(Campaign camp: allCampaignsForEmail){
	            allEmailTemplateNames.add(camp.Z_NomeEmailTemplate__c);
	        }
	        
	        List<Emailtemplate> emailTemplateList = [Select Id, name, developerName
	    											From	Emailtemplate
	    											where	developerName In: allEmailTemplateNames];
	        if(emailTemplateList.isEmpty()){
	          	sendAdminEmail(allCampaignsForEmail,idNom);
	            system.debug('sending admin email, no email template found');
	            result.put('errorMessage', 'Non è stato trovato nessun modello di email, contatta l\'amministratore del sistema'); 
	            return result;
	        }
	
	        List<CampaignTemplate> campaignsWithEmailTemplatesList = new List<CampaignTemplate>();
	        for(Campaign camp: allCampaignsForEmail){
	            for(Emailtemplate emailTemp: emailTemplateList){
	            	if(camp.Z_NomeEmailTemplate__c == emailTemp.developerName)
	                	campaignsWithEmailTemplatesList.add(new CampaignTemplate(emailTemp.Id, camp));
	        	}
	        }
	        
	        //se sono diversi c'è qualche problema con gli emailTemplate!!
	        system.debug('campaignsWithEmailTemplatesList size = ' +campaignsWithEmailTemplatesList.size());
	        system.debug('allCampaignsForEmail size = ' +allCampaignsForEmail.size());
	        if(campaignsWithEmailTemplatesList.size() != allCampaignsForEmail.size()){
	            sendAdminEmail(allCampaignsForEmail,idNom);
	            system.debug('sending admin email, no email template found');
	        }
	        
	        //01/05/2019:ABorsani: aggiunta per invio email a indirizzo desiderato creando contatto fittizio
	        //						Ticket 00024268 - Pulsanti invito nominativi/lead
            Contact tmpCon	=	new	Contact(AccountId	= nominativo.AccountId,
            								LastName   	= nominativo.Name, //EmailContentController.fakeContactLastName,
            								Email		= emailNom,
            								Z_Nominativo_Principale__c	= false,
            								ReferenteEmail__c			= idNom);
            								
            Database.DMLOptions dml = new Database.DMLOptions();
	        dml.DuplicateRuleHeader.allowSave   = true;
	        dml.optAllOrNone                    = true;
            WFCAFGUtilities.stop = true;
			Database.insert(tmpCon, dml);
			//
	        
	        //ora mando email
	        system.debug('prima invio mail');
	        //List<String> ccSender = new List<String>{userInfo.getUserId()};
	        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
	        Messaging.SingleEmailMessage email;
	        
	        for(CampaignTemplate camp: campaignsWithEmailTemplatesList){
	        	
				email = new Messaging.SingleEmailMessage();
	            email.templateid = camp.templateId;
	            email.setWhatId(camp.campagna.Id);
	            
	            //01/05/2019:ABorsani: sostituita per Ticket 00024268 - Pulsanti invito nominativi/lead
	            //email.targetobjectid = idNom;
	            email.targetobjectid = tmpCon.Id;
	            //
	            
	            //email.setCcAddresses(ccSender);
	            emailList.add(email);
	        }
	        //emailList[0].templateId = '0032000000PizHD';
	        
			List<Messaging.SendEmailResult> emailResults = new List<Messaging.SendEmailResult>();     
	        Set<id> targetIdsFailed = new Set<Id>();
	        try {
	            system.debug('§§§emailList. '+emailList);
	            emailResults = Messaging.sendEmail(emailList, false); //allOrNone = false, invio anche in caso di errore
	            system.debug('email inviate senza errori '+emailList);
	        } catch (Exception e) {
	            System.debug('Errore nell\' invio mail di invito campagna promozioni: ' +e.getMessage());
	            
	            errorMessage += 'Errore nell\' invio mail di invito campagne promozioni';
	            result.put('errorMessage', errorMessage);
	            return result;
	        }
	        
	        //01/05/2019:ABorsani: spostamento task invio email sul contatto originale per Ticket 00024268 - Pulsanti invito nominativi/lead
	        List<Task>	listTask	=	[select id, whoId
	        							from	Task
	        							where	whoId=:tmpCon.Id];
	        							
	        for(Task taEmail:	listTask){
	        
	        	taEmail.whoId	=	idNom;
	        }
	        update listTask;
	        //
	        
	        //01/05/2019:ABorsani: cancellazione contatto fittizio per Ticket 00024268 - Pulsanti invito nominativi/lead
	        delete tmpCon;
	        //
	        
	        String successMessage = '';
	        Boolean errorOccurred = false;
	        String singleErrorMessage = '';
	        system.debug('§§§emailResults: '+emailResults);
	        
	        List<Campaign> campaignListForAdminEmail = allCampaignsForEmail.clone();
	        for(integer i=0; i <emailResults.size(); i++){
	            Messaging.SendEmailResult rr = emailResults[i];
	            System.debug('Email result ' + rr.IsSuccess());
	            if(!rr.IsSuccess()){
	                errorOccurred = true;
	                system.debug('index: '+i);
	                system.debug('allCampaignsForEmail.size(): '+allCampaignsForEmail.size());
	                Messaging.SendEmailError[] errArr = rr.getErrors(); 
	                successMessage += 'errore per l\'invio alla campagna '+allCampaignsForEmail[0].name+ '\r\n';
	                singleErrorMessage += 'errore per l\'invio alla campagna '+allCampaignsForEmail[0].name+ '\r\n';
	                allCampaignsForEmail.remove(0);
	                targetIdsFailed.add(errArr[0].getTargetObjectId()); 
	                system.debug('errArr[0]: '+errArr[0]);           
	            }
	        }
	        
	        if(errorOccurred){
	            if(allCampaignsForEmail.isEmpty()){
	                Database.rollback(sp);
					sendAdminEmail(campaignListForAdminEmail, idNom);
	                result.put('errorMessage', singleErrorMessage);
	                return result;
	            }
	        }
	        system.debug('§§§targetIdsFailed: '+targetIdsFailed);
	        
	        system.debug('dopo invio mail');
	        
	        for(Campaign camp: allCampaignsForEmail){
	            //escludi in qualche modo quelle andate in errore
	            successMessage += 'Nominativo invitato alla campagna '+camp.Name + '\r\n';
	        }
	        result.put('successMessage', successMessage);
	        system.debug('§§§result: '+result);
        
        }catch(Exception e){
        	
        	if(sp!=null)
        		Database.rollback(sp);
        		
        	throw new AuraHandledException(SystemMessage.getWellFormedMessage(e));
        }
        
        return result;

    }

    @AuraEnabled
    public static String getUIThemeDescription() {
        String theme = UserInfo.getUiThemeDisplayed();
        return theme;
    }
    
    public static void sendAdminEmail(List<Campaign> campaignList, Id idNom){
        Messaging.SingleEmailMessage semail = new Messaging.SingleEmailMessage();
        try{
            Campaign__c campCs = Campaign__c.getInstance();
            String addresses = campCs.InvioErroriEmailCampagne__c;
            system.debug('§°§addresses: '+addresses);
            if(!String.isEmpty(addresses)){
                String[] sendingTo = new List<String>();
                sendingTo = addresses.split(',');
                semail.setToAddresses(sendingTo);
                semail.setSubject('Errore durante l\'invio email Campagna da nominativo');
                string bodyString = 'Errore durante l\'invio email Campagna da nominativo ' + idNom+ ' per le campagne: \n';
                for(Campaign camp: campaignList){
                    bodyString += camp.Name + '\n';
                }
                system.debug('§°§bodyString: '+bodyString);
                semail.setPlainTextBody(bodyString);
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {semail});
            }
        }
        catch(exception exc){
            system.debug('error occurred: '+exc);
        }
    }
    /*
    public static Boolean verificaChiusura(String idCamp) {
        Boolean ret = false;
        List < Campaign > lc = [Select Id, Name, Z_CF_Chiusura_Forzata__c From Campaign Where Id = : idCamp and Z_CF_Chiusura_Forzata__c = true];
        if (!lc.isEmpty())
            ret = true;
        return ret;
    }
*/
    public class CustomPromo {
        public Boolean invitato {get; set; }
        public Campaign promo {get; set; }
        public String invitatoDa {get; set; }
        public Integer numeroInviti {get; set; }
        public CustomPromo(Boolean inv, Campaign c, String invDa, Integer num) {
            invitato = inv;
            promo = c;
            invitatoDa = invDa;
            numeroInviti = num;
        }
    }
    public class CampaignTemplate {
        public Id templateId {
            get;
            set;
        }
        public Campaign campagna {
            get;
            set;
        }
        public CampaignTemplate(Id tId, Campaign c) {
            templateId = tId;
            campagna = c;
        }
    }
    
}