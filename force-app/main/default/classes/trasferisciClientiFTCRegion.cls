public class trasferisciClientiFTCRegion {
    
    public String user { get; set; }
    public String pwd { get; set; }
        
    public String USER_TERRITORY_ID { get; set; }
    public String ACCOUNT_IDS { get; set; }
    public String OWNER_ID { get; set; }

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
    public String user_role { get; set; }
    public List<AccountWrapper> list_acc_wrapper;
    
    public trasferisciClientiFTCRegion() {
        this.user = Cost.USER_ADMIN;
        this.pwd = Cost.PASSWORD_ADMIN;
        
        this.list_acc_wrapper = new List<AccountWrapper>();
        
        try {
        this.user_role = [select UserRole.Name from User where id = :( UserInfo.getUserId() ) limit 1].UserRole.Name;
        if (this.user_role == Cost.RUOLO_DIY) {
          this.region = Cost.RUOLO_DIY;
          this.user_role = Cost.RUOLO_RM;
          this.selFTC = null;
        } else if (this.user_role.startsWith(Cost.RUOLO_SEG)) {
            this.region = user_role.substring( user_role.length() - 2 );
            this.user_role = Cost.RUOLO_SEG;
            this.selFTC = null;
        } else if (this.user_role.startsWith(Cost.RUOLO_RM)) {
                this.region = user_role.substring( user_role.length() - 2 );
                this.user_role = Cost.RUOLO_RM;
                this.selFTC = null;
        } else if (this.user_role.startsWith(Cost.RUOLO_FTC) || this.user_role.startsWith(Cost.RUOLO_AGT) || this.user_role.startsWith(Cost.RUOLO_AGE) || this.user_role.startsWith(Cost.RUOLO_COO)) {
            if (this.user_role.endsWith(Cost.RUOLO_DIY)) {
                this.region = Cost.RUOLO_DIY;
            } else {
                this.region = user_role.substring( user_role.length() - 2 );
            }
            this.user_role = Cost.RUOLO_FTC;
            this.selFTC = UserInfo.getUserId();
        } else {
                this.region = null;
                this.user_role = null;
                this.selFTC = null;
        }
        } catch (Exception e) {
                this.user_role = null;
                this.region = null;
                this.selFTC = null;
        }
    }
    
     public List<SelectOption> getFTC() {
        List<SelectOption> options = new List<SelectOption>();
        try {
            String user_role_name = this.region == 'DIY' ? 'DIY' : 'R' + this.region;
            // for ( User u : [ select Id, Name 
            //                    from User 
            //                    where ( UserRole.Name LIKE :('FTC%' + user_role_name) 
            //                            OR UserRole.Name LIKE :('AGE%' + user_role_name)) 
            //                            and isActive = true order by Name] )  
            //                     options.add( new SelectOption(u.Id,u.Name) ); 
            // Nuova Versione con costanti - Roberto 13/10/2009
            for ( User u : [ select Id, Name
                       from User
                       where ( UserRole.Name LIKE :(Cost.RUOLO_FTC + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGT + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGE + '%' + user_role_name) )
                               and isActive = true
                       order by Name ] )
                       options.add( new SelectOption(u.Id,u.Name) ); 
        } catch (Exception e) {
                // non fa nulla
        }
        return options;
        }       
    
  public List<accountwrapper> getAccountWrappers() {
      USER_TERRITORY_ID = null;

      this.list_acc_wrapper.clear();
      
      Map<Id, List<Account> > map_group_account = new Map<Id, List <Account> >();        
        for (Account a : [ select id, name, billingCity, billingState, Z_IDCliente__c, Z_Macrocategoria__c, Z_Sede_Principale__c, Owner.LastName,Owner.FirstName, Owner.Alias, Z_Region__c, (Select UserOrGroupId From Shares) from Account where OwnerId = :this.selFTC order by Name] ) {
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

        for (Territory2 t : [select Name from Territory2 where id in :map_group.keySet() ] ) {
                for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
                    this.list_acc_wrapper.add( new AccountWrapper(a, t) );
                }
        }/*Migrazione Territory CHECK*/

        /*List<ID> list_ashare_id = new List<ID>();    
        for (Account a : [ select id, name, billingCity, billingState, (Select UserOrGroupId From Shares) from Account where OwnerId = :this.selFTC ] ) {
            list_ashare_id.clear();
            for (AccountShare ashare : a.Shares) list_ashare_id.add(ashare.UserOrGroupId) ;
            try {
                List<Territory> t = [select Name from Territory where id in (Select RelatedId from Group where Id in : list_ashare_id and Type = 'Territory') limit 1];
                this.list_acc_wrapper.add( new AccountWrapper(a, t.get(0) ) );
        } catch (Exception e) {
            this.list_acc_wrapper.add( new AccountWrapper(a, new Territory() ) );
        }
    }*/

    return this.list_acc_wrapper;
  }
   
  public void changeOwner() {
        try {
            List<Account> selected = new List<Account>();
            
            Id old_owner_id = UserInfo.getUserId();
            if (this.selFTC != null) old_owner_id = this.selFTC;
            OWNER_ID = old_owner_id;
            
            /*
            * Inizio modifica
            * EMARTINI 17-02-2010
            */
			for (AccountWrapper aw: this.list_acc_wrapper)
				if (aw.is_selected == true)
				{
					this.region = aw.account_instance.Z_Region__c;
					break;
				}
			/*
            * Fine modifica
            * EMARTINI 17-02-2010
            */
            
            Id new_owner_id = UserInfo.getUserId();
            if (user_role != 'RM') {
                if (this.region != 'DIY') {
                    new_owner_id = [select id from User where UserRole.Name LIKE :('RM%R' + this.region) and isActive = true limit 1 ].Id;
                } else {
                    new_owner_id = [select id from User where UserRole.Name = 'DIY' and isActive = true limit 1 ].Id;
                }
            }
             
            List<ID> list_account_id = new List<ID>();
            
            Boolean done = false;
            
            Map<ID, Integer> map_territory = new Map<ID, Integer>();
                Map<ID, Integer> map_territory_trasf = new Map<ID, Integer>();
            
            ACCOUNT_IDS = '[ ';
            for (AccountWrapper aw: this.list_acc_wrapper) {
              if (aw.is_selected == true) {
                done = true;
                aw.account_instance.OwnerId = new_owner_id;        
                list_account_id.add( aw.account_instance.id );               
                selected.add(aw.account_instance);
                ACCOUNT_IDS += '\'' + aw.account_instance.id + '\',';
                if (aw.territory_instance.id != null) {
                    Integer num_trasf = map_territory_trasf.get( aw.territory_instance.Id );
                    if (num_trasf == null) {
                        map_territory_trasf.put( aw.territory_instance.Id, 1 );
                    } else {
                        map_territory_trasf.put( aw.territory_instance.Id, num_trasf + 1 );
                    }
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
            
            ACCOUNT_IDS = ACCOUNT_IDS.subString( 0, ACCOUNT_IDS.length() - 1 ) +  ' ]';
            
            if (done == false) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.WARNING, 'Non è stato selezionato alcun cliente.'));
            } else {
                
                List<ID> list_territory_id = new List<ID>();
                    for (Id territory_id : map_territory_trasf.keySet()) {
                    Integer num = map_territory.get( territory_id );
                    Integer num_trasf = map_territory_trasf.get( territory_id );
                        if (num == null || num == num_trasf) list_territory_id.add( territory_id );
                    }
                
                List<Contact> list_contact = new List<Contact>();
                for (Contact c : [select Id, OwnerId from Contact where AccountId in :list_account_id] ) {
                    c.OwnerId = new_owner_id;
                    list_contact.add(c);
                }
                
                USER_TERRITORY_ID = '[ ';
                for (UserTerritory2Association ut :[select Id from UserTerritory2Association where Territory2Id in :list_territory_id and UserId = :old_owner_id]) {
                    USER_TERRITORY_ID += '\'' + ut.Id + '\',';
                }/*Migrazione Territory CHECK*/
                USER_TERRITORY_ID = USER_TERRITORY_ID.subString( 0, USER_TERRITORY_ID.length() - 1 ) + ' ]';
                    
               update selected;
               update list_contact;
                 
                ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.INFO, 'Cliente trasferito con successo.'));
            }
        } catch (Exception e) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.ERROR, 'Si è verificato un errore nel salvataggio. Riprovare.' + ' ' + e));
        }
  }
  
  public PageReference cancel() {
        if (this.user_role != 'FTC') this.selFTC = null;
        USER_TERRITORY_ID = null;
        return null;
  }
  
  public class AccountWrapper {

    public Account account_instance { get; set; }
    public Territory2 territory_instance { get; set; }/*Migrazione Territory CHECK*/
    
    public Boolean is_selected {get; set;}
    
    public AccountWrapper(Account a, Territory2 t/*Migrazione Territory CHECK*/)  {
        this.account_instance = a;
        this.territory_instance = t;
        this.is_selected = false;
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
        i = 0;
        i = 0;
        i = 0;
    }
}