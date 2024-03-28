/*Test Class: Test_TeamAzione*/
public class TeamAzioneHandler {
    
    public static void valorizzaIdVenditore(List<Z_Team_Azione__c> listNew, Map<Id,Z_Team_Azione__c> mapOld){

        set<Id> listVenditoriId  = new set<Id>();
        list<User> listUser = new list<User>();
        
        for(Z_Team_Azione__c myTeamAzione: listNew){
            listVenditoriId.add(myTeamAzione.Z_Utente__c);
        }

        if(!listVenditoriId.isEmpty()){
            listUser = [SELECT Id,UserName FROM User WHERE Id IN: listVenditoriId];
        }

        for(Z_Team_Azione__c myTeamAzione: listNew){
            myTeamAzione.IdProgetto__c = myTeamAzione.Z_Progetto__c;
            for(User myUser: listUser){

                if(mapOld == null && myTeamAzione.Z_Utente__c == myUser.Id){
                    myTeamAzione.UserNameVenditore__c=myUser.UserName;
                }
            }
        }
	}

}