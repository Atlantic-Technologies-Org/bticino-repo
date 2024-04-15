public class CLC_Wrappers {
    

    public class MainUiWrapper {
        @AuraEnabled public Boolean                 isError             {get;set;}
        @AuraEnabled public String                  errorMessage        {get;set;}
        @AuraEnabled public String                  filterAccountWhere  {get;set;}
        @AuraEnabled public AccountSchemaWrapper[]  accountWrapper      {get;set;} 
        
        @AuraEnabled public Account[]  accounts         {get;set;} 
        @AuraEnabled public String[]   accountIds        {get;set;}
        @AuraEnabled public Lead    currentLead       {get;set;} 

        public MainUiWrapper() {
            this.accountWrapper = new AccountSchemaWrapper[]{};
        }
    }

    public class AccountSchemaWrapper {
        @AuraEnabled public Account     account                {get;set;}
        @AuraEnabled public Contact[]   contacts        {get;set;}
    }

}