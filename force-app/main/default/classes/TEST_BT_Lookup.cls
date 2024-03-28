@isTest 
public class TEST_BT_Lookup {
    static testMethod void test() {
        	Account a=new Account();
        	a.Name='pippo';

    		BT_Lookup.getAccount('');
        	BT_Lookup.getAccount('pippo');


    }
}