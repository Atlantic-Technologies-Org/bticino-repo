public class SF1_PeopleController {
    @AuraEnabled
    public static SObject getPerson(Id recordId){
        List<SObject> conLst=[select  id,name,mobilephone, Z_LinkSMS__c  from contact where id=:recordId];
        List<SObject> leadLst=[select id,name,mobilephone, Z_LinkSMS__c  from lead where id=:recordId];
//        return Database.query(soql);
		if(!conLst.isEmpty()) return conLst.get(0);
        else if(!leadLst.isEmpty()) return leadLst.get(0);
        return null;
    }
    @AuraEnabled
    public static SObject save(SObject obj){
        update obj;
        return obj;
    }
}