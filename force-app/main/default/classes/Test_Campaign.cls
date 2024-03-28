/*
	Autore:	Andrea Borsani
	Data: 	14/07/2011
	Descrizione: classe di test per tutti gli sviluppi sulle campagne.
*/
@isTest
private class Test_Campaign {

	static testMethod void CampaignPrivacyController() {

		Campaign camp = [select id
		from Campaign
		limit 1];

		Test.startTest();

		List<CampaignMember> listCM = [select id,Z_Selected__c,Status, LeadId, ContactId
		from CampaignMember
		where CampaignId = :camp.Id];

		for(CampaignMember cm: listCM)
			cm.Z_Selected__c = true;
		update listCM;

		//system.debug('$$$ listCM '+listCM);

		PageReference pageRef = Page.InformativaPrivacy;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('campagna', camp.Id);
		CampaignPrivacyController ctrl = new CampaignPrivacyController();
		ctrl.selectAll();
		//ctrl.saveSelection();

		ctrl = new CampaignPrivacyController();
		ctrl.generatePDF();
		//ctrl.impostaSpedito();
		ctrl.deselectAll();
		ctrl.closePage();

		List<CampaignMemberStatus> listCms = [select id,Label
		from CampaignMemberStatus
		where CampaignId= :camp.Id
		order by SortOrder desc];

		Campaign__c camCost = [select id, DaInviare__c
		from Campaign__c
		limit 1];
		camCost.DaInviare__c = listCms[0].Label;
		update camCost;

		for(CampaignMember cm: listCM)
			cm.Status = camCost.DaInviare__c;
		update listCM;

		ctrl = new CampaignPrivacyController();
		List<CampaignPrivacyController.CustomMember> listCC = ctrl.members;
		for(CampaignPrivacyController.CustomMember cpccm: listCC)
			cpccm.selected = true;
		ctrl.impostaSpedito();
		ctrl.saveSelection();

		InformativaPrivacyComponent ipc = new InformativaPrivacyComponent();
		ipc.campId = camp.Id;
		ipc.contId = listCM[0].ContactId!=null?listCM[0].ContactId: null;
		ipc.leaId = listCM[0].LeadId!=null?listCM[0].LeadId: null;
		String value = ipc.content;

		Test.stopTest();
	}

	static testMethod void CampaignMemberController(){

		Campaign camp = [select id
		from Campaign
		limit 1];

		List<Contact> listCon = [select id
		from Contact];

		Test.startTest();

		PageReference pageRef = Page.memberStatus;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('campagna', camp.Id);
		ApexPages.currentPage().getParameters().put('contatto', listCon.get(0).Id);
		CampaignMemberController ctrl = new CampaignMemberController();

		ctrl.changeStatus();
		ctrl.cancel();

		ApexPages.currentPage().getParameters().clear();
		ApexPages.currentPage().getParameters().put('contatto', listCon.get(0).Id);
		ctrl = new CampaignMemberController();
		ctrl.changeStatus();

		Test.stopTest();
	}

	static testMethod void Test_CampaignHandler(){
		List<Stato_Membro_campagna_per_Tipo__mdt> MdCampaignStatusList = [Select Id, TipoCampagna__r.MasterLabel,Stato_Membro_Campagna__c,
				Default__c, Responded__c, Sort_Order__c
		from Stato_Membro_campagna_per_Tipo__mdt];

		system.debug('MdCampaignStatusList: '+MdCampaignStatusList);

		Campaign camp = TestMethod_Data.createCampaign();
		camp.Type = 'Promozione';
		Test.startTest();
		insert camp;

		Test.stopTest();
	}
	@testSetup
	static void generateData(){

		//Creo il cap, la nazione e il codice oggetto per l'entità account
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		Server__c servCS = TestMethod_Data.createServerCS();
		insert servCS;

		//Creazione custom setting per escludere campagna privacy contatto
		Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();

		//Creazione campagna email e cartacea 
		String year = String.valueOf(Date.today().year());

		List<Campaign> listCamp= new List<Campaign>();

		Campaign camp = TestMethod_Data.createCampaign();
		camp.Name = campCS.NomeEmail__c + ' - ' + year;
		listCamp.add(camp);

		Campaign campCart = TestMethod_Data.createCampaign();
		campCart.Name = campCS.NomeCartaceo__c + ' - ' + year;
		listCamp.add(campCart);

		insert listCamp;

		List<CampaignMemberStatus> listCMSAll = new List<CampaignMemberStatus>();
		for(Campaign campTmp: listCamp)
			listCMSAll.addAll(createSampleCampaignMemberStatus(campTmp));
		insert listCMSAll;

		//Creazione cliente
		Account acc= TestMethod_Data.createAccount();
		acc.Z_Posta_Elettronica__c ='';
		insert acc;
		WFCAFGUtilities.stop = false;

		//Creazione contatti sulla campagna cartacea
		List<Contact> listCon = new List<Contact>();
		Contact con;
		for(integer i=0;i<2;i++)
		{
			con = TestMethod_Data.creaContact();
			con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
			con.accountId = acc.Id;

			con.LastName	=	con.LastName+'_'+i;//01/03/2016 - Rotatori - Aggiunto per evitare "System.DmlException: Insert failed. First exception on row 0; first error: UNKNOWN_EXCEPTION"
			con.Email = 'myEmail'+i+'@test.com';
			WFCAFGUtilities.stop = false;
			listCon.add(con);
		}

		insert listCoN;

		//Creazione Lead per entrambe le campagne
		List<Lead> listLea = new List<Lead>();
		Lead lea = TestMethod_Data.creaLead();
		lea.Z_Area__c='M2';
		listLea.add(lea);

		lea = lea = TestMethod_Data.creaLead();
		lea.Z_Area__c='M2';
		lea.Email = 'myEmail@email.org';
		listLea.add(lea);

		insert listLea;
	}

	public static List<CampaignMemberStatus> createSampleCampaignMemberStatus(Campaign c){

		List<CampaignMemberStatus> listCMStatus = new List<CampaignMemberStatus>();

		listCMStatus.add(new CampaignMemberStatus(
				CampaignId = c.id,
				Label = 'My Val1',
				IsDefault = false,
				HasResponded = true,
				SortOrder = 99));

		listCMStatus.add(new CampaignMemberStatus(
				CampaignId = c.id,
				Label = 'My Val2',
				IsDefault = false,
				HasResponded = true,
				SortOrder = 98));

		return listCMStatus;
	}

}