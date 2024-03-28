/**
*	Autore: 			MRigamonti
*	Data creazione: 	10/06/2019
*	Descrizione:		Classe di test per CreaTrattativaNewController (copertura QA 82%)
*	Modifica:			
**/
@isTest
public class Test_CreaTrattativaNewController {
	static testmethod void CreaTrattativaNewController_Unit1(){
		//Creazione Account
		Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        //acc.Z_Macrocategoria__c = 'ST';
		acc.Z_MacroCat__c = 'GG';
        acc.Z_IdCliente__c='01-123';
        insert acc;
		system.debug('acc: '+acc);
        
        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
        //Recupero l'utente della gerarchia a cui associare la trattativa
        User u = [SELECT Name, UserName FROM User WHERE isActive = true AND UserRole.Name Like 'FTC-GG-%' AND Z_Coordinatore__c!=null LIMIT 1];

        //11/02/2016:ABorsani:unificazione modalità creazione trattativa
        //Opportunity oppty01 = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA,
		//		Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR01);
		Trattativa__c theTrattativa;
		theTrattativa = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLIN,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_01, 'MR01', acc,'23');//bicswitchon passo motivo spesa
		//Trattativa
        theTrattativa.ownerId= u.Id;
        theTrattativa.Cliente__c = acc.Id;
		theTrattativa.Anno_Dal__c=String.valueOf(dtFuture.year());
        theTrattativa.Anno_Al__c=String.valueOf(dtFuture.year());
        theTrattativa.Mese_Dal__c='01';
        theTrattativa.Mese_Al__c='12';
        //theTrattativa.TrattativaOneShot__c= false; BICSWITCHON , il flag non verrà più utilizzato
        theTrattativa.Sede_Invio_MO_NC__c=acc.Id;
        theTrattativa.Fatturato_Completato__c = false;
        theTrattativa.Z_Approv_scost1__c = false;
        theTrattativa.UltimoPeriodoScostamento__c = 0;
        //theTrattativa.Tipo_Trattativa__c = '13';
		theTrattativa.Template_Promo__c = true;
        update theTrattativa;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_MDN__c = theTrattativa.Tipo_Trattativa__c;
        insert articolo;

		//Righe MDN
        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = theTrattativa.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        //mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        //mdnRighe.Z_Gruppo__c = gruppop.Id;
        //mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

		//Profilo/Utente
		Profile idProf = [SELECT Id, Name FROM Profile WHERE Id=:userInfo.getProfileId()];
		User theUser = [SELECT Id, Name, Z_Area__c FROM User WHERE Id=:userInfo.getUserId()];

		//Abilitazioni MDN
		Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
		abil.Z_Attiva__c = true;
		abil.Z_MDN__c = '01';
		abil.Z_ModalitaRecupero__c = 'MR01';
		//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		//abil.Z_Region__c = '01';
		abil.Z_Region__c = theUser.Z_Area__c;
		abil.Z_PermettiAnnoSuccessivo__c = false;
		insert abil;

		//Abilitazioni Profili MDN
		Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
		ap.Abilitazioni_MDN__c = abil.id;
		ap.Z_MDN__c = abil.Z_MDN__c;
		ap.Z_Nome_profilo__c = idProf.Name;//'Z_FTC_MKT';
		ap.Z_Operazione__c = 'Creazione';
		//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		ap.Z_ExternalID__c = abil.Z_Region__c+
							'-'+abil.Z_MDN__c+'-'+'MR01'+'-'+idProf.Name/* 'Z_FTC_MKT' */+'-Creazione'; 
		ap.Z_Id_profilo__c = idProf.id;
		insert ap;

		
		//Generazione MDR per approvazione trattativa da classe Approvazione_Manager e generazione trattativa 04
		List<Z_MDN__c> listMDN = new List<Z_MDN__c>();
		
		//Trattativa 08
		Z_MDN__c mdn = new Z_MDN__c(name ='tratt04',Z_Codice__c=Cost.NEGOZIAZIONE_01,RecordTypeId=Cost.RECORD_TYPE_MDN);
		listMDN.add(mdn);
		
		//Modalita di recupero Extrasconto
		Z_MDN__c mdr = new Z_MDN__c(name =theTrattativa.Modalita_Recupero__c,Z_Codice__c='MR01', 
							recordTypeId=Cost.RECORD_TYPE_MDR, 
							Z_Modalita_Approvazione__c= Cost.APPROVAZIONE_MDN_02);		
		listMDN.add(mdr);
		insert listMDN;

		Campaign Campagna = TestMethod_Data.createCampaign();
		Campagna.Template_Promo_TO__c = theTrattativa.Id;
		Insert Campagna;

		PageReference pageRef = Page.CreaTrattativaNew;
		Test.setCurrentPage(pageRef);

        ApexPages.StandardController stsContr = new ApexPages.standardController(theTrattativa);
        
		Test.startTest();
		CreaTrattativaNewController creaTrattNew;

		//TEST 1 ******************************
		try {
			creaTrattNew = new CreaTrattativaNewController(stsContr);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }

		UserPermission__c upcs = new UserPermission__c(GestisciTrattativa__c = true, setupOwnerId = userinfo.getOrganizationId());
		insert upcs;

		//TEST 2 ******************************
		try {
			creaTrattNew = new CreaTrattativaNewController(stsContr);
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }

		//TEST 3 ******************************
		try {
			PageReference paginaDue = creaTrattNew.gotoPage2();
			apexpages.currentPage().getParameters().put('skip','2');
			apexpages.currentPage().getParameters().put('idcamp',Campagna.Id);
			paginaDue = creaTrattNew.gotoPage2();
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
	}
}