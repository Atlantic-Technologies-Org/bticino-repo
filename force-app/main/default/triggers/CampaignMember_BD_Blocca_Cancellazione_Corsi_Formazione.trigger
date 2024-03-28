// 
//Classe di test: Test_Corsi
trigger CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione on CampaignMember (before delete) {

    String forTest;
    String forTest2;
    String forTest3;
    String forTest4;
    String forTest5;
    String forTest6;
    List<CampaignMember> lcm = Trigger.old;
    
    User u = [Select Id, Name, Z_region_Utente__c, Alias, Profile.Name From User Where Id = :UserInfo.GetUserId()];
    if(VariabiliStatiche.runDeleteCampaignMember ) {
   		if(u.Profile.Name != Cost.Profile_Name_Amm && u.Profile.Name != Cost.Profile_Name_STCADM
       		&& u.Profile.Name != Cost.Profile_Name_WSADM  && u.Profile.Name != Cost.Profile_Name_STCFO && u.Profile.Name != Cost.Profile_Name_CRM) {
     		for(CampaignMember cmR : lcm) {
          		cmR.addError('ATTENZIONE: non avete i privilegi per eseguire questa operazione 111!');
          		break;
      		}
    	}
	}
}