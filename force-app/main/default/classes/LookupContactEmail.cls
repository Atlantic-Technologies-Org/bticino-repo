/*Test Class: TEST_LookupContactEmail*/
public class LookupContactEmail {
    
    public String accId{get; set;}
    public List<Contact> contacts{get;set;}
    public List<ContWrapper> contsWrppd{get;set;}
    public String currentAddrStr{get;set;}
    public Account myAccount{get;set;}
    public Boolean isLoaded {get;set;} 

    
    public LookupContactEmail(){
        isLoaded=false;
    }
    
    //# wrapper for contacts
    public class ContWrapper {
        public Contact con {get; set;}
        public Boolean selected {get; set;}

        public ContWrapper(Contact c) {
            con = c;
            selected = false;
        }
    }
    
    //### Methods
    public void populateContacts() {
        isLoaded=true;
        contsWrppd = new List<ContWrapper>();
        if (accId!=null){contacts = [SELECT Id,Name,Email FROM Contact WHERE AccountId=:accId ORDER BY lastName];}
        else {contacts = new List<Contact>();}
        
        for (Contact c: contacts){contsWrppd.add(new ContWrapper(c));}
        List<Account> listAcc = [SELECT Id,Name FROM Account WHERE Id=:accId];                      
        myAccount = !listAcc.isEmpty()? listAcc[0]: new Account();
    }
    
    public void putSelectedInAddr(){
        if ( (currentAddrStr!='') && !currentAddrStr.endsWith(',')) currentAddrStr+=',';
        for (ContWrapper cw: contsWrppd) {if (cw.selected && (cw.con.Email!=null) )  currentAddrStr+=cw.con.Email+',';}
    }

}