/*
 * Per trasferire un cliente dalla region all'FTC
 */
public class trasferisciClientiRegionFTC {

  // proprietà usate per inserire in user-territory tramite le API
  public String USER_TERRITORY { get; set; }
  public String ACCOUNT_IDS { get; set; }
  public String OWNER_ID { get; set; }

  // proprietà che permette il login per
  // l'interimento in user-territory
  public String user { get; set; }
  public String pwd { get; set; }

  // proprietà corrispondenti ai campi del form di ricerca
  public String ragSoc {get; set;}
  public String codCli {get; set;}
  public String citta {get; set;}
  public String provincia {get; set;}

  // FTC selezionato
  public ID selFTC { get; set; }
  
  // Provincia selezionata  
  public ID selProv { get; set; }
  
  // Ritorna false se non ci sono records 
  public Boolean no_records { 
    get {
      return this.list_acc_wrapper.size() == 0;
    }
  }
     
  // ritorna il Nome dell'FTC selezionato
  public String selFTC_Name { 
    get {
      if (this.selFTC != null) {
        try {
          return [ select Name
                   from User
                   where id = :this.selFTC ]
                .Name;
        } catch (Exception e) {
          return null;
        }
      } else {
        return null;
      }
    }
  }
     
  
  // ritorna il nome della provincia selezionata
  public String selProv_Name { 
    get {
      if (this.selFTC != null) {
        try {
          return [ select Name
                   from Territory2
                   where id = :this.selProv ]
                .Name;/*Migrazione Territory CHECK*/
        } catch (Exception e) {
          return null;
        }
      } else {
        return null;
      }
    }
  }
     
  // region dell'utente corrente
  public String region { get; set; }
  
  // ruolo dell'utente corrente
  public String user_role { get; set; }
    
  // id dell'RM di riferimento  
  public ID rm_id { get; set; }
  
  // nome dell'RM di riferimento
  public String rm_name { get; set; }
  
  // lista degli Account  
  public List<AccountWrapper> list_acc_wrapper;
    
  // Costruttore
  public trasferisciClientiRegionFTC() {
    
  // valorizzo i valori di user e password per l'inserimtno in user-territory attraverso le API
  this.user = Cost.USER_ADMIN;
  this.pwd = Cost.PASSWORD_ADMIN;
  
  // inizializzo la lista degli account e la provincia selezionata
  this.list_acc_wrapper = new List<AccountWrapper>();
  this.selProv = null;

   try {
    // ricavo il ruolo dell'utente corrente
      this.user_role = [ select UserRole.Name
                         from User
                         where id = :UserInfo.getUserId()
                         limit 1 ]
                      .UserRole.Name;

      // se l'utente corrente è un DIY
      if (this.user_role == Cost.RUOLO_DIY) {
        this.region = Cost.REGION_DIY;
        this.user_role = Cost.RUOLO_RM;
        this.selFTC = null;
        this.rm_id = UserInfo.getUserId();
        this.rm_name = UserInfo.getName();

      } else if (this.user_role.startsWith(Cost.RUOLO_SEG)) {
        // se l'utente corrente è una segretaria di region
        this.region = user_role.substring( user_role.length() - 2 );
        this.user_role = Cost.RUOLO_RM;
        this.selFTC = null;
        User u = [ select Id, Name
                   from User
                   where UserRole.Name = :(Cost.RM_STARTS_WITH + 'R' + this.region)
                   and isActive = true
                   limit 1 ];
        this.rm_id = u.Id;
        this.rm_name = u.Name;

      } else if (this.user_role.startsWith(Cost.RUOLO_RM)) {
        // se l'utente corrente è un RM
        this.region = user_role.substring( user_role.length() - 2 );
        this.user_role = Cost.RUOLO_RM;
        this.selFTC = null;
        this.rm_id = Userinfo.getUserId();
        this.rm_name = UserInfo.getName();

      } else if (this.user_role.startsWith(Cost.RUOLO_FTC) || this.user_role.startsWith(Cost.RUOLO_AGT) || this.user_role.startsWith(Cost.RUOLO_AGE)  || this.user_role.startsWith(Cost.RUOLO_COO)) {
system.debug('$$$$ SONO FTC');      	
        // se l'utente corrente è un FTC, un AGT, una AGE o un COO
        User u;
        if (this.user_role.endsWith(Cost.RUOLO_DIY)) {
        	
        	 // se l'utente corrente è un FTC - DIY
          u = [ select Id, Name
                from User where
                UserRole.Name = :Cost.RUOLO_DIY
                and isActive = true
                limit 1 ];
          this.region = Cost.REGION_DIY;
        } else if(this.user_role.endsWith(Cost.RUOLO_KAP)) {
system.debug('$$$$ SONO FTC_KAP');         
          // se l'utente corrente è un FTC_KAP
          this.region = ApexPages.currentPage().getParameters().get('reg');
          u = [ select Id, Name
                from User
                where UserRole.Name = :(Cost.RM_STARTS_WITH + 'R' + this.region)
                and isActive = true
                limit 1 ];
        }
        else
        {
        	// se l'utente corrente è un FTC, un AGT o un COO della region
          this.region = user_role.substring( user_role.length() - 2 );
          u = [ select Id, Name
                from User
                where UserRole.Name = :(Cost.RM_STARTS_WITH + 'R' + this.region)
                and isActive = true
                limit 1 ];
        }
        this.user_role = Cost.RUOLO_FTC;
        this.selFTC = UserInfo.getUserId();
        this.rm_id = u.id;
        this.rm_name = u.name;

      } else {
        // se l'utente corrente non è nessun di quelli sopra
        this.region = null;
        this.user_role = null;
        this.selFTC = null;
        this.rm_id = null;
        this.rm_name = null;
      }

    } catch (Exception e) {

      this.user_role = null;
      this.region = null;
      this.selFTC = null;
      this.rm_id = null;
      this.rm_name = null;

      ApexPages.addmessage( new ApexPages.Message(ApexPages.severity.INFO, '' + e) );
    }
  }

  // ritorna la lista degli FTC della region
  public List<SelectOption> getFTC() {
    List<SelectOption> options = new List<SelectOption>();
    
    try {
      // ricavo il ruolo degli
      // FTC da selezionare
      String user_role_name = (this.region == Cost.REGION_DIY ? Cost.RUOLO_DIY : 'R' + this.region);
      
      // ricavi tutti gli user con il ruolo che inizia con FTC 
            for ( User u : [ select Id, Name
                       from User
                       where ( UserRole.Name LIKE :(Cost.RUOLO_FTC + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGT + '%' + user_role_name)
                               or UserRole.Name LIKE :(Cost.RUOLO_AGE + '%' + user_role_name) )
                             and isActive = true
                       order by Name ] )
        options.add( new SelectOption(u.Id,u.Name) );  
    
    } catch (Exception e) {}

    return options;
  }

  // ritorna la lista delle provincie della region 
  public List<SelectOption> getAree() {
    // lista dei risultati
    List<SelectOption> options = new List<SelectOption>();

    // se la region è DIY la lista è NULLA
    if (this.region == Cost.REGION_DIY) return null;
    
    try {
        // ricavo le aree della region
        for (Territory2 t : [ select Id, Name from Territory2 where Name Like :('R' + this.region + '%') and Description LIKE 'Area%' ORDER BY Name ] )
          options.add( new SelectOption(t.Id, t.Name) );/*Migrazione Territory CHECK*/
system.debug('aree: ' + options);

    } catch (Exception e) {
        // non fa nulla
    }
    
    return options;
  }

  public List<accountwrapper> getAccountWrappers() {

    USER_TERRITORY = null;

    this.list_acc_wrapper.clear();

    Map<Id, List<Account> > map_group_account = new Map<Id, List <Account> >();
system.debug('per validare rm_id: ' + rm_id + ', ragSoc: ' + this.ragSoc + ', codCli: ' + codCli + ', citta: ' + citta + ', provincia: ' + provincia);
    if (this.ragSoc == null || this.ragSoc.length() < 3)
    {
        this.ragSoc = ragSoc;
        return null;
    }
    else
    {system.debug('per validare rm_id: ' + rm_id + ', ragSoc: ' + this.ragSoc + ', codCli: ' + codCli + ', citta: ' + citta + ', provincia: ' + provincia);
        // ricavo gli account della region
        // hanno come titolare il RM della region
        for (Account a : [ select id, name, billingCity, billingState, Z_IDCliente__c, Z_Macrocategoria__c, Z_Sede_Principale__c, Owner.LastName,Owner.FirstName, Owner.Alias, ( select UserOrGroupId From Shares)
                           from Account
                           where OwnerId = :this.rm_id AND Name LIKE :(this.ragSoc + '%') AND Z_IDCliente__c LIKE :('%' + this.codCli + '%') AND BillingCity LIKE :('%' + this.citta + '%') AND BillingState LIKE :('%' + this.provincia + '%')
                           order by Name  ] ) {
system.debug('Clienti region filtrati: ' + a);
         
          // creo un mappa con chiave ID del gruppo o dell'utente e valore
          // la lista di tutti gli account correlati
          for (AccountShare ashare : a.Shares) {
        
            List<Account> list_account = map_group_account.get(ashare.UserOrGroupId);
            if ( list_account == null ) {
              list_account = new List< Account >();
              map_group_account.put( ashare.UserOrGroupId, list_account );
            }
            list_account.add(a);
        
          }
system.debug('map_group_account: ' + map_group_account);
        }
        
        // ricavo la mappa dei territory con i gruppi collegati    
        Map<Id, Id> map_group = new Map<Id, Id>();
        for (Group g : [ select Id, RelatedId
                         from Group
                         where ID in :map_group_account.keySet()
                               and Type = 'Territory' ] ) {
          map_group.put(g.RelatedId,  g.Id);
        }
system.debug('map_group: ' + map_group);
        
        // collegato i territory con gli account nella lista degli account wrapper
        if (this.selProv == null) {

          for (Territory2 t : [ select Name
                               from Territory2
                               where id in :map_group.keySet()] ) {
            for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
              this.list_acc_wrapper.add( new AccountWrapper(a, t) );
            }
          }/*Migrazione Territory CHECK*/
        
        } else {
system.debug('selprov: ' + this.selProv + ' , ' + selProv);

          for (Territory2 t : [ select Name
                               from Territory2
                               where ID in :map_group.keySet()
                               and id = :selProv ] ) {
            for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
              this.list_acc_wrapper.add( new AccountWrapper(a, t) );
            }
          }/*Migrazione Territory CHECK*/
        
        }
        
system.debug('accountWrapper: ' + list_acc_wrapper);
        
        return this.list_acc_wrapper;
     }
  }

  // cambia il titolare del cliente e dei contatti collegati
  public void changeOwner() {
    try {
      List<Account> selected = new List<Account>();

      OWNER_ID = this.selFTC;

      USER_TERRITORY = '[ ';
      ACCOUNT_IDS = '[ ';

      boolean done = false;

      List<ID> list_account_id = new List<ID>();
      List<ID> list_territory_id = new List<ID>();

      for (AccountWrapper aw: this.list_acc_wrapper) {
        if (aw.is_selected == true) {
          done = true;
          aw.account_instance.OwnerId = this.selFTC;        
          list_account_id.add( aw.account_instance.id );               
          selected.add(aw.account_instance);
          ACCOUNT_IDS += '\'' + aw.account_instance.id + '\',';
          /*if (aw.territory_instance.id != null) {
            USER_TERRITORY += ' { UserId: \''+ this.selFTC +'\', TerritoryId: \''+ aw.territory_instance.id +'\' },';
          }*/
        }
      }

      USER_TERRITORY = USER_TERRITORY.subString( 0, USER_TERRITORY.length() - 1 ) + ' ]';
      ACCOUNT_IDS = ACCOUNT_IDS.subString( 0, ACCOUNT_IDS.length() - 1 ) +  ' ]';

        if (done == false) {
                ApexPages.addmessage(new ApexPages.Message(ApexPages.severity.WARNING, 'Non è stato selezionato alcun cliente.'));
        } else {        
            List<Contact> list_contact = new List<Contact>();
            for (Contact c : [select Id, OwnerId from Contact where AccountId in :list_account_id] ) {
                c.OwnerId = this.selFTC;
                list_contact.add(c);
            }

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
        this.selProv = null;
        USER_TERRITORY = null;
        return null;
      }
  
    public class AccountWrapper {

        public Account account_instance { get; set; }
        public Territory2 territory_instance { get; set; }/*Migrazione Territory CHECK*/
        
        public Boolean is_selected {get; set;}
        
        public AccountWrapper(Account a, Territory2 t/*Migrazione Territory CHECK*/)  {
            this.account_instance = a;
            this.territory_instance = t;/*Migrazione Territory CHECK*/
            this.is_selected = false;
        }
    
    }
}