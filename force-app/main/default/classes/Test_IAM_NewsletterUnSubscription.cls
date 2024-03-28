@isTest
public class Test_IAM_NewsletterUnSubscription {
	
	public static testmethod void IAM_NewsletterUnSubscription1(){
        Test.startTest();

		list<CampaignMember> listCM = [Select id, Z_SW_TienimiAgg__c, Z_RP_TienimiAgg__c, Z_EV_TienimiAgg__c, campaign.type 
                                    	From CampaignMember
                                    	Where campaign.type = 'Newsletter'];
        
        // Add parameters to page URL
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        String sCRID = listCM.get(0).Id;
        
        //Accesso senza portal user valida
        mapParams.put('cmid', sCRID);          
		IAM_NewsletterUnSubscription idns =new IAM_NewsletterUnSubscription();
		
		idns.likeDelete=true;
		idns.deleteSubscription();
		
        Test.stopTest();
	 	
	}

	public static testmethod void IAM_NewsletterUnSubscription2(){
        Test.startTest();

		list<CampaignMember> listCM = [Select id, Z_SW_TienimiAgg__c, Z_RP_TienimiAgg__c, Z_EV_TienimiAgg__c, campaign.type 
                                    	From CampaignMember
                                    	Where campaign.type != 'Newsletter'];
        
        // Add parameters to page URL
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        String sCRID = listCM.get(0).Id;
        
        //Accesso senza portal user valida
        mapParams.put('cmid', sCRID);          
		IAM_NewsletterUnSubscription idns =new IAM_NewsletterUnSubscription();
		
		idns.likeDelete=true;
		idns.deleteSubscription();
		
        Test.stopTest();
	 	
	}
	 
	@testSetup
	static void generateData() {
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
		
		//Creazione campagna Newsletter e Email 
     	String year = String.valueOf(Date.today().year());
     	
     	List<Campaign> listCamp= new List<Campaign>();

 		Campaign camp = TestMethod_Data.createCampaign();
 		camp.Name = campCS.NomeEmail__c + ' - ' + year;
 		camp.type = 'Newsletter';
 		listCamp.add(camp);
 		
 		Campaign campEmail = TestMethod_Data.createCampaign();
 		campEmail.type = 'Email';
 		campEmail.Name = campCS.NomeEmail__c + year;
 		listCamp.add(campEmail);
 		
 		insert listCamp;
 		
 		/*
 		List<CampaignMemberStatus> listCMSAll = new List<CampaignMemberStatus>();
 		for(Campaign campTmp: listCamp)
 			listCMSAll.addAll(createSampleCampaignMemberStatus(campTmp));
 		insert listCMSAll;
 		*/
 		//Creazione cliente
		Account acc= TestMethod_Data.createAccount();
		acc.Z_Posta_Elettronica__c ='';
		insert acc;
		WFCAFGUtilities.stop = false;
		
 		//Creazione contatti sulla campagna email
		List<Contact> listCon = new List<Contact>();
		//Contact con;
		for(integer i=0;i<2;i++)
		{
			Contact con = TestMethod_Data.creaContact();
			con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
			con.accountId = acc.Id;
			
			con.LastName	=	con.LastName+'_'+i;//01/03/2016 - Rotatori - Aggiunto per evitare "System.DmlException: Insert failed. First exception on row 0; first error: UNKNOWN_EXCEPTION"
			con.Email = 'myEmail'+i+'@test.com';
			WFCAFGUtilities.stop = false;
			listCon.add(con);
		}
		
		insert listCoN;
		
		List<CampaignMember> listCM = new List<CampaignMember>();
		CampaignMember cm1 = TestMethod_Data.createCampaignMember();
		CampaignMember cm2 = TestMethod_Data.createCampaignMember();
		cm1.ContactId = listCon.get(0).Id;
		cm2.ContactId = listCon.get(1).Id;
		cm1.CampaignId = camp.Id;
		cm2.CampaignId = campEmail.Id;
		listCM.add(cm1);
		listCM.add(cm2);
		
		insert listCM;
		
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
	/*
	public static List<CampaignMemberStatus> createSampleCampaignMember(Campaign c){
 		List<CampaignMember> listCM = new List<CampaignMember>();
 		CampaignMember tmpCM;
 		
 		List<Contact> 	listCon = mapCon.values();
 		integer 		conSize = listCon.size();
 		integer 		k = 2;
 		for(integer i=0; i<conSize; i++){
 			
			tmpCM 				= TestMethod_Data.createCampaignMember();
        	tmpCM.ContactId 	= listCon.get(i).Id;
        	tmpCM.CampaignId 	= mapCamp.values().get(0).Id;
        	
        	if(i<k)
        		tmpCM.Z_RegistrTransfOrd__c = true;
        		
			listCM.add(tmpCM);
		}
 		
        insert listCM;		
		///////////////
		
		List<CampaignMember> listCampMembers = new List<CampaignMember>();
		
		listCampMembers.add(new CampaignMember(
				            CampaignId = c.id,
				            Label = 'My Val1',
				            IsDefault = false,
				            HasResponded = true,
				            SortOrder = 99));
				            
		listCampMembers.add(new CampaignMember(
				            CampaignId = c.id,
				            Label = 'My Val2',
				            IsDefault = false,
				            HasResponded = true,
				            SortOrder = 98));
		
		return listCampMembers;
	}*/

}