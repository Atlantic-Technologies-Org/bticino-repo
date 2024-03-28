@istest
public class Test_CampaignMember_BU_AggiornaStato {

     static testMethod void NuovoMembro() {
     	/*
     	//Creazione campagna email e cartacea 
     	
     	Campaign__c campCS = Campaign__c.getInstance();
     	String year = String.valueOf(Date.today().year()+5);
     	
     	List<Campaign> listCamp= new List<Campaign>();

 		Campaign camp = TestMethod_Data.createCampaign();
 		camp.Name = campCS.NomeEmail__c + ' - ' + year;
 		listCamp.add(camp);
 		
 		camp = TestMethod_Data.createCampaign();
 		camp.Name = campCS.NomeCartaceo__c + ' - ' + year;
 		listCamp.add(camp);
 		
 		insert listCamp;
		
		//Creazione cliente
		gestioneParcoUtenti.isRunParcoClienti();
		WFCAFGUtilities.stop = true;
		Account acc= TestMethod_Data.createAccount();
		acc.Z_Posta_Elettronica__c ='';
		insert acc;
        Account acc2= TestMethod_Data.createAccount();
		acc2.Z_Posta_Elettronica__c ='';
		insert acc2;
		WFCAFGUtilities.stop = false;
		VariabiliStatiche.runCreazioneNominativoWeb = true;
		//Creazione contatti sulla campagna cartacea
		List<Contact> listCon = new List<Contact>();
		Contact con;
		for(integer i=0;i<5;i++)
		{
			con = TestMethod_Data.creaContact();
			con.LastName	=	con.LastName+'_'+i;
            if(i<3)
				con.accountId = acc.Id;
            else
                con.accountId = acc2.Id;
			con.Z_MacroCat__c = acc.Z_MacroCat__c; 
			
			listCon.add(con);
		} 	
        insert Listcon;
 		
 		//Creazione membri campagna
 		List<CampaignMember> listCM = new List<CampaignMember>();
 		CampaignMember cm;
 		for(integer i=0;i<5;i++)
		{
			cm = TestMethod_Data.createCampaignMember();
        	cm.ContactId = listCon.get(i).Id;
        	cm.CampaignId = camp.Id;
            cm.status = cost.Stato_MembroCampagna_Abilitato;
            cm.Z_AcquistoSecondario__c = false;
            
			listCM.add(cm);
		}
 		
        insert listCM;
        
        List<CampaignMember> listUpdate = new List<CampaignMember>(); 
         for(integer j=0;j<4;j++){
        	listCM[j].status = cost.Stato_MembroCampagna_Acquistato;
         	listUpdate.add(listCM[j]);
         }    
        Update listUpdate;
        */
    }
}