/*Test Class: Test_TeamAzione*/
trigger TeamAzione on Z_Team_Azione__c (before insert, after insert) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
        	TeamAzioneHandler.valorizzaIdVenditore(Trigger.new, null); 
        }
    }
}