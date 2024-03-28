@isTest
public class Test_Util_Nazione {
    static testMethod void test01() {
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        nazione.Z_EnableGdpr__c = true;
        insert nazione;
        list<String> listNaz= new list<String>();
        
        listNaz.add('IT');
        
        Test.startTest();
        Util_Nazione.getNazioneByName(listNaz);
        List<String> mirko = Util_Nazione.listCountryGdpr;
        Test.StopTest();
    }
}