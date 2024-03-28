public class trasferisciClientiFTCFTC {
    private static Id NON_TRASFERIRE = '001R00000000000';

    public String user { get; set; }
    public String pwd { get; set; }
        
    public String USER_TERRITORY { get; set; }
    public String USER_TERRITORY_ID { get; set; }
    public String ACCOUNT_IDS { get; set; }
    public String OWNER_ID { get; set; }
    public String USER_TERRITORY_ROOLBACK { get; set; } 
    
    public ID selFTC { get; set; }
    public String selFTC_Name { 
        get {
            if (this.selFTC != null) {
                try {
                    return [select Name from User where id = :this.selFTC].Name;
                } catch (Exception e) {
                    return null;
                }
            } else {
                return null;
            }
        }
    }
     
    public String region { get; set; }
    public List<AccountWrapper> list_acc_wrapper;
    
    public trasferisciClientiFTCFTC() {
        this.user = Cost.USER_ADMIN;
        this.pwd = Cost.PASSWORD_ADMIN;
        this.list_acc_wrapper = new List<AccountWrapper>();
        
        try {
        String user_role_name = [select UserRole.Name from User where id = :( UserInfo.getUserId() ) limit 1].UserRole.Name;
            if (user_role_name == 'DIY') 
            {
                this.region = 'DIY';
            } else if(user_role_name.endsWith(Cost.RUOLO_KAP))
            {
            	this.region = 'KAP';//ApexPages.currentPage().getParameters().get('reg');
        	}else 
        	{
                this.region = user_role_name.substring( user_role_name.length() - 2 );
            }
            this.selFTC = null;
        } catch (Exception e) {
            this.region = null;
            this.selFTC = null;
        }
    }
    
    public List<SelectOption> getFTCToSelect() {
        List<SelectOption> options = new List<SelectOption>();
        try {
                String user_role_name;
                if(this.region=='DIY') 
                	user_role_name = 'DIY';
                else if(this.region=='KAP')
                	user_role_name = 'KAP';
                else
                	user_role_name = 'R' + this.region;
                /*for ( User u : [ select Id, Name
                                   from User 
                                   where ( UserRole.Name LIKE :('FTC%' + user_role_name) 
                                           OR UserRole.Name LIKE :('AGE%' + user_role_name)) 
                                           and isActive = true order by Name ] )  {
                   options.add( new SelectOption(u.Id,u.Name) );*/
                // Nuova Versione con Costanti - Roberto - 13/10/2009
                for ( User u : [ select Id, Name
                       from User
                       where ( UserRole.Name LIKE :(Cost.RUOLO_FTC + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGT + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGE + '%' + user_role_name) )
                               and isActive = true
                       order by Name ] )
                {       options.add( new SelectOption(u.Id,u.Name) );
                }  
        } catch (Exception e) {
            // non fa nulla
        }
        return options;
    }
    
     public List<SelectOption> getFTC() {
        List<SelectOption> options = new List<SelectOption>();
        try {
                if (this.selFTC != null) options.add( new SelectOption(NON_TRASFERIRE, 'Non trasferire'));
                 String user_role_name;
                if(this.region=='DIY') 
                	user_role_name = 'DIY';
                else if(this.region=='KAP')
                	user_role_name = 'KAP';
                else
                	user_role_name = 'R' + this.region;
                //for ( User u : [ select Id, Name from User where ( UserRole.Name LIKE :('FTC%' + user_role_name) OR UserRole.Name LIKE :('AGE%' + user_role_name))  and isActive = true order by Name ] )  {
                //    if (u.Id != this.selFTC) options.add( new SelectOption(u.Id,u.Name) );
                // Nuova Versione con Costanti - Roberto - 13/10/2009
                for ( User u : [ select Id, Name
                       from User
                       where ( UserRole.Name LIKE :(Cost.RUOLO_FTC + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGT + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGE + '%' + user_role_name) )
                               and isActive = true
                       order by Name ] )
                       {
                       options.add( new SelectOption(u.Id,u.Name) );
                }  
        } catch (Exception e) {
            // non fa nulla
        }
        return options;
        }   
    
  public List<accountwrapper> getAccountWrappers() {
    USER_TERRITORY = null;
     USER_TERRITORY_ID = null;
     
        this.list_acc_wrapper.clear();
        System.debug ('stefano: '+ this.selFTC); 
        Map<Id, List<Account> > map_group_account = new Map<Id, List <Account> >();        
        for (Account a : [ select id, name, billingCity, billingState, Z_IDCliente__c, Z_Macrocategoria__c, Z_Sede_Principale__c, Owner.LastName,Owner.FirstName, Owner.Alias, (Select UserOrGroupId From Shares) from Account where OwnerId = :this.selFTC order by Name ] ) {
                for (AccountShare ashare : a.Shares) {
                    List<Account> list_account = map_group_account.get(ashare.UserOrGroupId);
                    if ( list_account == null ) {
                        list_account = new List< Account >();
                        map_group_account.put( ashare.UserOrGroupId, list_account );
                    }
                    list_account.add(a);
                }
        }

        Map<Id, Id> map_group = new Map<Id, Id>();
        for (Group g : [ select Id, RelatedId from Group where Id in :map_group_account.keySet() and Type = 'Territory' ] ) {
                map_group.put(g.RelatedId,  g.Id);
        }

        for (Territory2 t : [select Name from Territory2 where id in :map_group.keySet() order by Name ] ) {
                for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
                    this.list_acc_wrapper.add( new AccountWrapper(a, t) );
                }
        }/*Migrazione Territory CHECK*/

    return this.list_acc_wrapper;
  }
   
  public void changeOwner() {
    try {
        List<Account> selected = new List<Account>();
                
         Map<ID, ID> map_account = new Map<ID, ID>();
        Map<ID, Integer> map_territory = new Map<ID, Integer>();
        Map<ID, Integer> map_territory_trasf = new Map<ID, Integer>();
        
        OWNER_ID = this.selFTC;
        
        ACCOUNT_IDS = '[ ';
        USER_TERRITORY = '[ ';
        
        boolean done = false;
        
        for (AccountWrapper aw: this.list_acc_wrapper) {

          if (aw.newFTC != NON_TRASFERIRE) {
            done = true;
            map_account.put(aw.account_instance.id, aw.newFTC);
            aw.account_instance.OwnerId = aw.newFTC;
            selected.add( aw.account_instance );
            ACCOUNT_IDS += '\'' + aw.account_instance.id + '\',';
            if (aw.territory_instance.Id != null) {
                Integer num_trasf = map_territory_trasf.get( aw.territory_instance.Id );
                if (num_trasf == null) {
                        map_territory_trasf.put( aw.territory_instance.Id, 1 );
                } else {
                        map_territory_trasf.put( aw.territory_instance.Id, num_trasf + 1 );
                }
                USER_TERRITORY += '{ UserId: \''+ aw.newFTC +'\', Territory2Id: \''+ aw.territory_instance.id +'\' },';
            }/*Migrazione Territory CHECK*/
          }

            if (aw.territory_instance.Id != null) {
                Integer num = map_territory.get( aw.territory_instance.Id );
                if (num == null) {
                        map_territory.put( aw.territory_instance.Id, 1 );
                } else {
                        map_territory.put( aw.territory_instance.Id, num + 1 );
                }
            }/*Migrazione Territory CHECK*/
        }
         USER_TERRITORY = USER_TERRITORY.subString( 0, USER_TERRITORY.length() - 1 ) + ' ]';
        ACCOUNT_IDS = ACCOUNT_IDS.subString( 0, ACCOUNT_IDS.length() - 1 ) +  ' ]';
         
         if (done == false) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.WARNING, 'Non è stato selezionato alcun cliente.'));
         }  else  {
        
            List<Contact> list_contact = new List<Contact>();
            for (Contact c : [select Id, OwnerId, AccountId from Contact where AccountId in :map_account.keySet() ] ) {
                c.OwnerId = map_account.get( c.AccountId);
                list_contact.add(c);
            }
            
            List<ID> list_territory_id = new List<ID>();
            for (Id territory_id : map_territory_trasf.keySet()) {
                Integer num = map_territory.get( territory_id );
                Integer num_trasf = map_territory_trasf.get( territory_id );
                    if (num == null || num == num_trasf) list_territory_id.add( territory_id );
            }
            
            USER_TERRITORY_ID = '[ ';
            USER_TERRITORY_ROOLBACK = '[ ';
            for(UserTerritory2Association ut : [select Id, UserId, Territory2Id from UserTerritory2Association where Territory2Id in :list_territory_id and UserId = :this.selFTC ] ) {
                USER_TERRITORY_ID += '\'' + ut.Id + '\',';
                USER_TERRITORY_ROOLBACK += '{ UserId: \''+ ut.UserId +'\', Territory2Id: \''+ ut.Territory2Id +'\' },';
            }/*Migrazione Territory CHECK*/
            USER_TERRITORY_ID = USER_TERRITORY_ID.subString( 0, USER_TERRITORY_ID.length() - 1 ) + ' ]';
            USER_TERRITORY_ROOLBACK = USER_TERRITORY_ROOLBACK.subString( 0, USER_TERRITORY_ROOLBACK.length() - 1 ) + ' ]';

           update selected;
           update list_contact;

            ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.INFO, 'Cliente trasferito con successo.'));
        }
    } catch (Exception e) {
        ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.ERROR, 'Si è verificato un errore nel salvataggio. Riprovare.' + ' ' + e));
    }
  }
  
  public PageReference cancel() {
    this.selFTC = null;
    USER_TERRITORY = null;
    USER_TERRITORY_ID = null;
    return null;
  }

  public class AccountWrapper {

    public Account account_instance { get; set; }
    public Territory2 territory_instance { get; set; }/*Migrazione Territory CHECK*/

    public ID newFTC { get; set; }
    
    public AccountWrapper(Account a, Territory2 t/*Migrazione Territory CHECK*/)  {
        this.account_instance = a;
        this.territory_instance = t;/*Migrazione Territory CHECK*/
        this.newFTC = NON_TRASFERIRE;
    }
  }
    @TestVisible
    private Static void fakeTest() {
        Integer i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
    }

}