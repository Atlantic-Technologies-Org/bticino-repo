/*
    Test classes: Test_WFCA, Test_WFCAFG, Test_Account, Test_WebServices_New
*/
global class AccountUtilities {

    static final String CLASS_NAME = AccountUtilities.class.getName();
    
    // Imposta la region e il titolare del cliente
    // Utilizzato per l'inserimento background
    public static Account setOwnerAndRegion(Account a) {
        // se il CAP di Fatturazione non è impostato non imposta i campi
        if (a.BillingState != null && a.BillingState != '') {

            // ricavo i recordo da AccountShare per il dato cliente
            List<Id> list_ashare_id = new List<Id>();
            for (AccountShare ashare : [ select UserOrGroupId from AccountShare where AccountId = :a.id ] ) {
                list_ashare_id.add( ashare.UserOrGroupId );
            }

            // ricavo il gruppo sulla base che associa il cliente al territorio
            Group g = [ select RelatedId from Group where Id in :list_ashare_id and Type ='Territory' limit 1];

            // ricavo il nome del territorio di appartenenza del cliente
            String territory_name = [select Name from Territory2 where Id = :g.RelatedId].Name;

            // imposto la region e il titolare sulla base del territorio ricavato
            if ( territory_name.startsWith(Cost.REGION_STARTS_WITH) ) {
                a.Z_Region__c = territory_name.substring( 1, 3 );
                a.OwnerId = [select Id from User where UserRole.Name = :('RM-R' + a.Z_Region__c) limit 1].Id;
            } else if (territory_name.startsWith(Cost.DIY_REGION_STARTS_WITH) ) {
                a.Z_Region__c = territory_name.split('-')[1];
                a.OwnerId = [select Id from User Where UserRole.Name = 'DIY' limit 1].Id;
            }/*Migrazione Territory CHECK*/
            // Modifica Roberto 17/09/2010 - Imposta campo Regional Manager uguale a Titolare del cliene
            a.Z_RM_WEA__c = a.OwnerId;
        }

        return a;
    }

    // Imposta la region del cliente
    // Utilizzato per l'inserimento foreground così che l'FTC possa ancora modificare il cliente
    public static Account setRegion(Account a) {
        
        String debugPrefix = '###' +CLASS_NAME+'.setRegion ';
        
        // se il CAP di Fatturazione non è impostato non imposta i campi
        if (a.BillingState != null && a.BillingState != '') {

            // ricavo i recordo da AccountShare per il dato cliente
            system.debug('BOB H2O Account ID : ' + a.id);
            system.debug('BOB H2O BILLINGSTATE : ' + a.BillingState);
            List<Id> list_ashare_id = new List<Id>();
            for (AccountShare ashare : [ select UserOrGroupId from AccountShare where AccountId = :a.id ] ) {
                list_ashare_id.add( ashare.UserOrGroupId );
                system.debug('BOB H2O User or Group id: ' +  ashare.UserOrGroupId);
            }

            // ricavo il gruppo sulla base che associa il cliente al territorio
            Group g = [ select RelatedId from Group where Id in :list_ashare_id and Type ='Territory' limit 1];
            system.debug('BOB H2O Gruppo : ' + g);
            // ricavo il nome del territorio di appartenenza del cliente
            //Edit EScudo 06/05/18 set di region e area basato su territorio
            //String territory_name = [select Name from Territory where Id = :g.RelatedId].Name;
            Territory2 territory = [select Name, Z_MacroArea__c, Z_Region__c
                                    from Territory2
                                    where Id = :g.RelatedId];
            
            system.debug(debugPrefix+'accTerritory:' +territory);
            // imposto la region e il titolare sulla base del territorio ricavato
            a.Z_Region__c       = territory.Z_Region__c;
            a.Z_MacroArea__c    = territory.Z_MacroArea__c;
            
            system.debug(debugPrefix+'acc macroarea:' +a.Z_MacroArea__c);
            if(String.isNotBlank(territory.Z_Region__c)){
                if ( territory.Z_Region__c.startsWith(Cost.REGION_STARTS_WITH) ) {
                    List<User> managerList = [select Id from User where UserRole.Name LIKE 'RVM%' and Z_Area__c =:a.Z_MacroArea__c limit 1];
                    if(!managerList.isEmpty())
                        a.Z_RM_WEA__c = managerList[0].Id;
                } else if (territory.Z_Region__c == Cost.DIY_REGION_STARTS_WITH) {
                    List<User> managerList = [select Id from User Where UserRole.Name = 'DIY' limit 1];
                    if(!managerList.isEmpty())
                        a.Z_RM_WEA__c = managerList[0].Id;
                }
            }/*Migrazione Territory CHECK*/
        }

        return a;
    }

/*
 *   isAccGG è il metodo che verifica se il cliente passato è un GG testando il campo Z_Macrocategoria__c
 *
 *   @param ID accountId: l'ID dell'Account di cui si vuol sapere se è un GG
 *   @return Booleab: l'esito del controllo
 */
    webservice static Boolean isAccGG(ID accountId)
    {
        String macrocat = [select Z_Macrocategoria__c from Account where Id = :accountId][0].Z_Macrocategoria__c;

        if (macrocat == Cost.MACROCAT_GG)
            return true;
            //Ramona - 10/11/2009
        else if (macrocat == Cost.MACROCAT_IQ)
            return true;
            //Ramona - 20/11/2009
        else if (macrocat == Cost.MACROCAT_RIV)
            return true;
        else
            return false;
    }

/*
 *   areAccsEqual è il metodo che verifica se due Account sono uguali rispetto ai campi dell'anagrafica base
 *
 *   @param Account acc1: il primo Account
 *   @param Account acc2: il secondo Account
 *   @return Booleab: l'esito del controllo
 */
    public static Boolean areAccsEqual(Account acc2, Account acc1)
    {
        Boolean token = true;

        if (acc1.Name != acc2.Name)
            token = false;
        else if (acc1.Z_Codice_Fiscale__c != acc2.Z_Codice_Fiscale__c)
            token = false;
        else if (acc1.Z_Partita_IVA__c != acc2.Z_Partita_IVA__c)
            token = false;
        else if (acc1.BillingStreet != acc2.BillingStreet)
            token = false;
        else if (acc1.BillingCity != acc2.BillingCity)
            token = false;
        else if (acc1.BillingPostalCode != acc2.BillingPostalCode)
            token = false;
        else if (acc1.BillingState != acc2.BillingState)
            token = false;
        else if (acc1.BillingCountry != acc2.BillingCountry)
            token = false;
        else if (acc1.Phone != acc2.Phone)
            token = false;
        else if (acc1.Fax != acc2.Fax)
            token = false;
        else if (acc1.Z_Posta_Elettronica__c != acc2.Z_Posta_Elettronica__c)
            token = false;
        else if (acc1.Z_Region__c != acc2.Z_Region__c)
            token = false;
        else if (acc1.Z_Flag_Gruppo__c != acc2.Z_Flag_Gruppo__c)
            token = false;
        else if (acc1.Z_Gruppo__c != acc2.Z_Gruppo__c)
            token = false;
        else if (acc1.Z_Flag_Consorzio__c != acc2.Z_Flag_Consorzio__c)
            token = false;
        else if (acc1.Z_Consorzio__c != acc2.Z_Consorzio__c)
            token = false;
        else if (acc1.Z_Codice_Servizi__c != acc2.Z_Codice_Servizi__c)
            token = false;
        else if (acc1.Z_Classe_MyHome__c != acc2.Z_Classe_MyHome__c)
            token = false;
        else if (acc1.NumberOfEmployees != acc2.NumberOfEmployees)
            token = false;
// Roberto 21/10/2016
//        else if (acc1.Z_Cliente_Seguito__c != acc2.Z_Cliente_Seguito__c)
//            token = false;
        else if (acc1.Z_Rifiuta_Dati_Sell_Out__c != acc2.Z_Rifiuta_Dati_Sell_Out__c)
            token = false;
        else if (acc1.website != acc2.website)
            token = false;
        // Roberto 16/05/2017 per dismissione campi
        //else if (acc1.Z_Coordinate_Geografiche_Y__c != acc2.Z_Coordinate_Geografiche_Y__c)
        //    token = false;
        //else if (acc1.Z_Coordinate_Geografiche_X__c != acc2.Z_Coordinate_Geografiche_X__c)
        //    token = false;
        else if (acc1.description != acc2.description)
            token = false;

        return token;
    }

/*
 *   mapAccount è il metodo che mappa i campi dell'anagrafica base diun Account in quelli di un secondo Account
 *
 *   @param Account acc: il primo Account
 *   @param Account target: il secondo Account, quello i cui campi vengono sovrascritti
 *   @return Account: l'Account target modificato
 */
    public static Account mapAccount(Account acc, Account target)
    {
        target.Name = acc.Name;
        target.OwnerId = acc.OwnerId;
        target.RecordTypeId = acc.RecordTypeId;
        target.Z_Codice_Fiscale__c = acc.Z_Codice_Fiscale__c;
        target.Z_Partita_IVA__c = acc.Z_Partita_IVA__c;
        target.BillingStreet = acc.BillingStreet;
        target.BillingCity = acc.BillingCity;
        target.BillingPostalCode = acc.BillingPostalCode;
        target.BillingState = acc.BillingState;
        target.BillingCountry = acc.BillingCountry;
        target.Phone = acc.Phone;
        target.Fax = acc.Fax;
        target.Z_Posta_Elettronica__c = acc.Z_Posta_Elettronica__c;
        target.Z_Region__c = acc.Z_Region__c;
        target.Z_Flag_Gruppo__c = acc.Z_Flag_Gruppo__c;
        target.Z_Gruppo__c = acc.Z_Gruppo__c;
        target.Z_Flag_Consorzio__c = acc.Z_Flag_Consorzio__c;
        target.Z_Consorzio__c = acc.Z_Consorzio__c;
        target.Z_Codice_Servizi__c = acc.Z_Codice_Servizi__c;
        target.Z_Classe_MyHome__c = acc.Z_Classe_MyHome__c;
        target.NumberOfEmployees = acc.NumberOfEmployees;
        // Roberto 21/10/2016
        // target.Z_Cliente_Seguito__c = acc.Z_Cliente_Seguito__c;
        target.Z_Rifiuta_Dati_Sell_Out__c = acc.Z_Rifiuta_Dati_Sell_Out__c;
        target.website = acc.website;
        // Roberto 16/05/2017 per dismissione campi
        //target.Z_Coordinate_Geografiche_Y__c = acc.Z_Coordinate_Geografiche_Y__c;
        //target.Z_Coordinate_Geografiche_X__c = acc.Z_Coordinate_Geografiche_X__c;
        target.description = acc.description;
        target.Z_Macrocategoria__c = acc.Z_Macrocategoria__c;
        target.Z_Name_Norm__c = acc.Z_Name_Norm__c;
        target.Z_BillingStreet_Norm__c = acc.Z_BillingStreet_Norm__c;
        target.Z_BillingCity_Norm__c = acc.Z_BillingCity_Norm__c;
        target.Z_Phone_Norm__c = acc.Z_Phone_Norm__c;
        target.Z_Stato_Fatt__c = acc.Z_Stato_Fatt__c;

        return target;
    }

/*
 *   willBeDuplicate è il metodo che controlla se l'istanza di Account che si vuole inserire o modificare ...
 *   ... è già presente in anagrafica (Account o Lead).
 *   Il metodo richiama Score.CalculateScore(Account,Boolean) verificando se il punteggio è maggiore o uguale ...
 *   ... alla soglia indicata ed in tal caso sengnala un errore.
 *
 *   @param Account acc: l'Account che si vuol inserire o modificare
 *   @param Account oldAcc: l'Account com'era prima della modifica
 *   @param Boolean insMod: indica se si sta eseguendo un'operazione di insert(true) o di update(false)
 *   @param Integer threshold: indica la soglia oltre la quale si considera duplicato un Account
 *   @return Boolean: l'esito del controllo
 */
    public static Boolean willBeDuplicate(Account acc,Account oldAcc,Boolean insMod,Integer threshold)
    {
        Boolean duplicate = false;

        // DA TOGLIERE
        return duplicate; //Lcoccia 03/02/2016 aggiunto per eseguire test merge
        // FINE DA TOGLIERE

        // Eseguo il controllo di deduplica solo se si sta effettuando un inserimento ...
        // ... o se la modifica interessa almeno uno dei campi su cui si basa il calcolo del punteggio
        //17/05/2011:ABorsani: aggiunta condizione sullo stato fatturabilità e variazione p.iva
        if (insMod || (!insMod && (acc.Name != oldAcc.Name || acc.BillingStreet != oldAcc.BillingStreet ||
                                   acc.BillingCity != oldAcc.BillingCity || acc.Phone != oldAcc.Phone ||
                                   (!acc.Z_Stato_Fatt__c || acc.Z_Partita_IVA__c != oldAcc.Z_Partita_IVA__c))))
        {   // 07/03/2011:ABorsani: commentato perché modificato il tipo di dato restituito dal metodo
            //                      Score.CalculateScore
            //String[] scoreAndTable = Score.CalculateScore(acc,insMod);
            //Integer punteggio = Integer.valueOf(scoreAndTable[0]);
            //String text = scoreAndTable[1];
            //
            //if(punteggio >= threshold)
            //{
            //    duplicate = true;
            //    acc.addError('Esiste già fra i ' + text + ' un cliente con le stesse Ragione Sociale, Via, Città o Telefono');
            //}

            //16/05/2011:ABorsani: aggiunto controllo su partita iva e fatturabilità cliente
            List<Score.ScoreAccountOrLead> listAccLead = Score.CalculateScore(acc,insMod);
            String error = 'Esistono i seguenti clienti/prospect con le stesse Ragione Sociale, Via, Città o Telefono: ';
            String duplicati;
            boolean isFirst = true;
            system.debug('$$$ acc.Z_Stato_Fatt__c '+acc.Z_Stato_Fatt__c+ ' - acc.Z_Partita_IVA__c '+acc.Z_Partita_IVA__c+ ' - insMod '+insMod);
            if(!acc.Z_Stato_Fatt__c && !insMod)
            {   //Il cliente è fatturabile e siamo in modifica
                for(Score.ScoreAccountOrLead sal:listAccLead)
                    if(sal.score >= threshold)
                    {
                        //system.debug('$$$ sal.acc.Z_Stato_Fatt__c '+sal.acc.Z_Stato_Fatt__c+' - sal.acc.Z_Partita_IVA__c '+sal.acc.Z_Partita_IVA__c);

                        //16/05/2011:ABorsani: i clienti fatturabili, con la stessa PIVA devono essere considerati duplicati
                        if(sal.acc!=null)
                        {   //Account
                            if(!sal.acc.Z_Stato_Fatt__c && acc.Z_Partita_IVA__c==sal.acc.Z_Partita_IVA__c)
                            {
                                duplicate = true;
                                if(!isFirst)
                                    duplicati += ', Cliente fatturabile ['+sal.acc.Z_IDCliente__c+']';
                                else
                                {
                                    duplicati = 'Cliente fatturabile ['+sal.acc.Z_IDCliente__c+']';
                                    isFirst = false;
                                }
                            } //if(sal.acc.Z_Stato_Fatt__c && acc.Z_Partita_IVA__c==sal.acc.Z_Partita_IVA__c)
                            else
                                if(sal.acc.Z_Stato_Fatt__c)
                                { //Cliente trovato NON fatturabile
                                    duplicate = true;
                                    if(!isFirst)
                                        duplicati += ', Cliente ['+sal.acc.Z_IDCliente__c+']';
                                    else
                                    {
                                        duplicati = 'Cliente ['+sal.acc.Z_IDCliente__c+']';
                                        isFirst = false;
                                    }
                                } //if(sal.acc.Z_Stato_Fatt__c)
                        } //if(sal.acc!=null)
                        else
                        {   //Lead
                            duplicate = true;
                            if(!isFirst)
                                duplicati += ', Prospect ['+sal.lead.Z_ID_Lead__c+']';
                            else
                            {
                                duplicati = 'Prospect ['+sal.lead.Z_ID_Lead__c+']';
                                isFirst = false;
                            }
                        } //else di if(sal.acc!=null)
                    } //if(sal.score >= threshold)
            } //if(acc.Z_Stato_Fatt__c)
            else
            {   //Il cliente NON è fatturabile oppure siamo in inserimento
                for(Score.ScoreAccountOrLead sal:listAccLead)
                    if(sal.score >= threshold)
                    {
                        duplicate = true;
                        if(!isFirst)
                            duplicati += (sal.acc!=null?(', Cliente ['+sal.acc.Z_IDCliente__c+']'):
                                                        (', Prospect ['+sal.lead.Z_ID_Lead__c+']'));
                        else
                        {
                            duplicati = (sal.acc!=null?('Cliente ['+sal.acc.Z_IDCliente__c+']'):
                                                       ('Prospect ['+sal.lead.Z_ID_Lead__c+']'));
                            isFirst = false;
                        }
                    } //if(sal.score >= threshold)
            } //else di if(acc.Z_Stato_Fatt__c)

            if(duplicate)
                    acc.addError(error + duplicati);

        } //if (insMod ||

        // Se stiamo eseguendo una modifica su campi diversi da Name, BillingStreet, BillingCity e Phone ...
        // ... il codice precedente non viene eseguito e ritorniamo false (non duplicato)

        return duplicate;
    }

/*
 *   isRegionOK è il metodo che controlla che gli utenti creino clienti solo dove il proprio ruolo lo permette:
 *   Gli utenti il cui ruolo contiene -R (agenti, segretarie, coordinatori, FTC) devono creare clienti solo nella region XX
 *   Gli utenti il cui ruolo contiene DIY devono creare clienti solo nelle region DIY
 *   Tutti gli altri possono creare in qualsiasi territorio
 *
 *   16/12/2013:ABorsani: aggiunto parametro roleName per evitare la ripetizione della query sul ruolo
 *
 *   @param String region: la region a cui è stato assegnato il cliente (XX o DIY)
 *   @return Boolean: l'esito del controllo
 */
    public static Boolean isRegionOK(String accountArea, String userArea)
    {
        String diy = Cost.DIY_REGION_STARTS_WITH;
        Boolean regionOK = false;

        //11/06/18 EScudo: gestisco permessi con nuovo campo su utente

        // Gli utenti il cui ruolo contiene -R (agenti, segretarie, coordinatori, FTC) devono creare clienti solo nella region XX
        // Gli utenti il cui ruolo contiene DIY devono creare clienti solo nelle region DIY (la lunghezza di Z_Region__c è 3 in questo caso -> ACN,ACS,ANO,ANE,...)
        // Tutti gli altri possono creare in qualsiasi territorio (anche il territorio "Estero")
        /*
        if (roleName.contains('-R') || roleName.contains(diy)){

            if (roleName.contains('-R' + region) || (roleName.contains(diy) && region.length() == 3)) // In futuro si potrebbe usare Cost.SET_DIY_TERR.contains(region)
                regionOK = true;
            // 25/08/2016 RDellAcqua: Modifica per gestire la creazione da parte di utenti
            //						  R31 e R32 nei territori di entrambe le region
           if ( (region == '31' || region == '32') && ( roleName.contains('-R31') || roleName.contains('-R32') ) )
           		regionOK = true;
        }
        else
            regionOK = true;
        */
        system.debug('userArea '+ userArea);
        system.debug('accountArea '+ accountArea);
        if(isMacroArea(userArea)  || userArea == diy){
            if(userArea == accountArea || (isDyiChild(accountArea) && userArea == diy))
                regionOK = true;
        }
        else
            regionOK = true;

        return regionOK;
    }

    //08/11/2013:ABorsani: restituisce la macrocategoria in base al prefisso
    //della categoria
    public static String getMacrocat(String catPrefix){

        String retVal;

        List<Schema.PicklistEntry> listPE = Account.Z_Macrocategoria_BT__c.getDescribe().getPicklistValues();
        for(Schema.PicklistEntry pe: listPE)
            if(pe.isActive() && pe.getValue().startsWith(catPrefix)){
                retVal = pe.getValue();
                break;
            }

        return retVal;
    }

    //16/12/2013:ABorsani: creato metodo che restituisce il nome del ruolo dell'utente attuale
    public static String getUserRoleName(){

        List<UserRole> listUR = [select Name from UserRole where Id = :UserInfo.getUserRoleId()];
        return (!listUR.isEmpty()? listUR[0].Name: '');
    }

    //11/06/18: EScudo: restituisco nuovo campo area su User
    public static String getUserArea(){

        List<User> listUsers = [select Name,Z_Area__c from User where Id = :UserInfo.getUserId() And Z_Area__c != null];
        return (!listUsers.isEmpty()? listUsers[0].Z_Area__c: '');
    }

    //11/06/18: EScudo: ritorno se valore = M1, M2, M3 o M4
    public static Boolean isMacroArea(String area){

        List<Account_Areas_By_Type__mdt> accAreaTypes = [Select id, developerName, AreaType__c
                                                            from Account_Areas_By_Type__mdt Where AreaType__c = 'MacroArea'];
        Boolean isMacroArea = false;
        for(Account_Areas_By_Type__mdt accAreaType: accAreaTypes){
            if(area == accAreaType.developerName){
                isMacroArea = true;
                break;
            }
        }
        return isMacroArea;
    }
    //11/06/18: EScudo: ritorno se valore figlio di DIY
    public static Boolean isDyiChild(String area){

        List<Account_Areas_By_Type__mdt> accAreaTypes = [Select id, developerName, AreaType__c
                                                            from Account_Areas_By_Type__mdt Where AreaType__c = 'DIY'];
        Boolean isDyi = false;
        for(Account_Areas_By_Type__mdt accAreaType: accAreaTypes){
            if(area == accAreaType.developerName){
                isDyi = true;
                break;
            }
        }
        return isDyi;
    }

    //16/12/2013:ABorsani: creato metodo che recupera l'utente RM della region
    public static User getRMAttivo(String region){

        string roleNamePrefix = Cost.RUOLO_RVM + '%';
        //system.debug('$$$ roleNameCC '+roleNameCC);
        //recuperiamo l'id SF del ruolo
        //UserRole role = [select id, name
        //                   from UserRole
        //            where Name = :roleName limit 1];
        //
        //User IdUser = [ select id, name
        //                from User
        //                where UserRoleId = :Role.id limit 1];
        //

        //Recuperiamo l'id dell'utente con ruolo RM
        List<User> listRM = [SELECT id, name
                             FROM   User
                            WHERE   UserRole.name Like: roleNamePrefix AND
                                    isActive = true AND
                                    Z_Area__c =: region
                            LIMIT 1];

        system.debug('### '+CLASS_NAME+' roleNamePrefix '+roleNamePrefix+' - IdUser '+listRM);

        return (!listRM.isEmpty()?listRM[0]: new User());
    }

    //2014-04-01:sanastasi:verifica del carattere di controllo della partita iva
    public static Boolean checkVAT(String pi) {

        Boolean isValid = false;

        if (pi.length() == 11) {
            List<Integer> piChar = new List<Integer>();

            // Roberto: 22/10/2014 Modifica per evitare partite IVA = 0000000000
            // che da check digit positivo
            if ( pi == '00000000000')
                 return IsValid;

            Integer z = 0;
            for (Integer i = 0; i < 11; i++) {

                // Verifico che i caratteri siano dei numeri
                if(!pi.substring(i, i+1).isNumeric()) {
                    return isValid;
                }

                Integer num = Integer.valueOf(pi.substring(i, i+1));
                piChar.add(num);
                if(math.mod(i+1,2) == 0 && num >= 5)
                    z++;
            }
            Integer x = piChar.get(0)+piChar.get(2)+piChar.get(4)+piChar.get(6)+piChar.get(8)+piChar.get(10);
            Integer y = 2 * (piChar.get(1)+piChar.get(3)+piChar.get(5)+piChar.get(7)+piChar.get(9));

            Integer t = math.mod((x+y+z),10);
            if (t == 0)
                isValid = true;
        }

        return isValid;

    }

    //2015-02-25: Controllo Pubblica Amministrazione
    public static String checkPA(String pi) {

        // Se la pIva è nulla ritorno ''
        if(pi == '' || pi == null) return pi;

        if (pi.length() == 13) {
            // Partita IVA con identificativo Nazione, elimino i primi due caratteri
            pi = pi.substring(2);
        }

        // Verifico se la PIVA è nella tabelle delle PIVA della Pubbblia Amm.
        List<Z_PivaAmmPub__c> paPiva = [select Z_Partita_IVa__c,Z_Data_Avvio_SFE__c
                                    from Z_PivaAmmPub__c
                                   where Z_Partita_IVa__c = :pi limit 1];

        if(!paPiva.isEmpty()) {
            // Partita Iva Trovata, ritorno la data di Avvio
            pi = paPiva[0].Z_Data_Avvio_SFE__c;
        }else{
            // Partita Iva Non Trovata ritorno stringa vuota
            pi='';
        }

        return pi;

    }

    // 2015-08-07:rdellacqua
    // verifica campo nazione estero se popolato viene
    // verificata la sigla nazione per evitare i controlli nel trigger
    // Account_AI_AU_Aggiorna_PIva_CodFisc_CC
    public static Z_Nazione__c getNazioneById (Id idNaz ) {

         return [select Z_Codice__c
                   from Z_Nazione__c
                  where ID = :idNaz];

    }

    //2014-04-01:rdellacqua:verifica del carattere di controllo della partita iva
    // accetta in imput PIva cn IT e senza
    // ritorna PIva comprensiva di IT se valida, altrimenti una stringa vuota.
    public static String checkVATfull(String pi) {

        Boolean isValid = false;

        // Se la pIva è nulla ritorno ''
        if(pi == '' || pi == null) return pi;

        if (pi.length() == 13) {
            // Partita IVA con identificativo Nazione, elimino i primi due caratteri
            pi = pi.substring(2);
        }
        // Boolean istrue = checkVAT(pi);

        if (checkVAT(pi) ) {
            pi = 'IT'+pi;
        }else
        {
            pi = '';
        }

        return pi;

    }

    //05/06/2014:ABorsani: aggiunto metodo utilizzato dallo IAM
    public static Z_Nazione__c getNazioneByCodice(String codice){

        return [select Id
                from Z_Nazione__c
                where Z_Codice__c = :codice limit 1];
    }

    public static boolean checkCodiceFiscale(String taxCode){

        boolean isValid = true;

        if(taxCode!=null){

            taxCode = taxCode.toUpperCase();

            //Creazione mappa caratteri posizione dispari
            Map<String, Integer> mapOdd = new Map<String, Integer>();
            createMapOddChars(mapOdd);

            //Creazione mappa caratteri posizione pari
            Map<String, Integer> mapEven = new Map<String, Integer>();
            createMapEvenChars(mapEven);

            //Creazione mappa carattere di controllo
            Map<Integer, String> mapCheck = new Map<Integer, String>();
            createCheckMap(mapCheck);

            //Esclusione carattere di controllo
            integer cfSize = taxCode.length()-1;
            if(cfSize==15){
                system.debug('$$$ cfSize '+cfSize);
                //integer s, c, i, k, z, indexFirst, indexSecond, check;

                integer totale=0, indexFirst, check;
                String alfaChar, controlloChar;
                integer k;
                for(k=0; k< cfSize; k++){

                    //Verifico se sono all'ultimo carattere
                    alfaChar = taxCode.substring(k,k+1);

                    system.debug('$$$ alfaChar '+alfaChar);

                    if(Math.Mod(k,2)==0){    //Posizione pari

                        if(!mapEven.containsKey(alfaChar)){
                            isValid = false;
                            break;
                        }else
                            indexFirst = mapEven.get(alfaChar);

                    }else                    //Posizione dispari
                        if(!mapOdd.containsKey(alfaChar)){
                            isValid = false;
                            break;
                        }else
                            indexFirst = mapOdd.get(alfaChar);

                    totale += indexFirst;

                } //for(k =0; k< cfSize; k++)

                if(isValid){

                    check = math.mod(totale, 26);
                    String lastChar = taxCode.substring(k);
                    controlloChar = mapCheck.get(check);

                    system.debug('$$$ totale '+totale+' - check '+check+' - controlloChar '+controlloChar+ ' - lastChar '+lastChar);
                    isValid = lastChar==controlloChar;
                }
            }else{
                isValid = false;
                system.debug('$$$ lunghezza CF non valida');
            }
        }else
            isValid = false;

        return isValid;
    }

    //16/06/2014:ABorsani: mappa che contiene la corrispondenza per i caratteri in posizione pari
    static void createMapEvenChars(Map<String, Integer> mapEven){

        mapEven.put('0',1);
        mapEven.put('1',0);
        mapEven.put('2',5);
        mapEven.put('3',7);
        mapEven.put('4',9);
        mapEven.put('5',13);
        mapEven.put('6',15);
        mapEven.put('7',17);
        mapEven.put('8',19);
        mapEven.put('9',21);
        mapEven.put('A',1);
        mapEven.put('B',0);
        mapEven.put('C',5);
        mapEven.put('D',7);
        mapEven.put('E',9);
        mapEven.put('F',13);
        mapEven.put('G',15);
        mapEven.put('H',17);
        mapEven.put('I',19);
        mapEven.put('J',21);
        mapEven.put('K',2);
        mapEven.put('L',4);
        mapEven.put('M',18);
        mapEven.put('N',20);
        mapEven.put('O',11);
        mapEven.put('P',3);
        mapEven.put('Q',6);
        mapEven.put('R',8);
        mapEven.put('S',12);
        mapEven.put('T',14);
        mapEven.put('U',16);
        mapEven.put('V',10);
        mapEven.put('W',22);
        mapEven.put('X',25);
        mapEven.put('Y',24);
        mapEven.put('Z',23);

    }

    //16/06/2014:ABorsani: creato metodo che restituisce la mappa dei caratteri in posizione dispari
    static void createMapOddChars(Map<String, Integer> mapOdd){

        mapOdd.put('0',0);
        mapOdd.put('1',1);
        mapOdd.put('2',2);
        mapOdd.put('3',3);
        mapOdd.put('4',4);
        mapOdd.put('5',5);
        mapOdd.put('6',6);
        mapOdd.put('7',7);
        mapOdd.put('8',8);
        mapOdd.put('9',9);
        mapOdd.put('A',0);
        mapOdd.put('B',1);
        mapOdd.put('C',2);
        mapOdd.put('D',3);
        mapOdd.put('E',4);
        mapOdd.put('F',5);
        mapOdd.put('G',6);
        mapOdd.put('H',7);
        mapOdd.put('I',8);
        mapOdd.put('J',9);
        mapOdd.put('K',10);
        mapOdd.put('L',11);
        mapOdd.put('M',12);
        mapOdd.put('N',13);
        mapOdd.put('O',14);
        mapOdd.put('P',15);
        mapOdd.put('Q',16);
        mapOdd.put('R',17);
        mapOdd.put('S',18);
        mapOdd.put('T',19);
        mapOdd.put('U',20);
        mapOdd.put('V',21);
        mapOdd.put('W',22);
        mapOdd.put('X',23);
        mapOdd.put('Y',24);
        mapOdd.put('Z',25);

    }

    static void createCheckMap(Map<Integer, String> mapCheck){

        mapCheck.put(0,'A');
        mapCheck.put(1,'B');
        mapCheck.put(2,'C');
        mapCheck.put(3,'D');
        mapCheck.put(4,'E');
        mapCheck.put(5,'F');
        mapCheck.put(6,'G');
        mapCheck.put(7,'H');
        mapCheck.put(8,'I');
        mapCheck.put(9,'J');
        mapCheck.put(10,'K');
        mapCheck.put(11,'L');
        mapCheck.put(12,'M');
        mapCheck.put(13,'N');
        mapCheck.put(14,'O');
        mapCheck.put(15,'P');
        mapCheck.put(16,'Q');
        mapCheck.put(17,'R');
        mapCheck.put(18,'S');
        mapCheck.put(19,'T');
        mapCheck.put(20,'U');
        mapCheck.put(21,'V');
        mapCheck.put(22,'W');
        mapCheck.put(23,'X');
        mapCheck.put(24,'Y');
        mapCheck.put(25,'Z');
    }

    //23/05/2014:ABorsani: metodo utilizzato per recuperare il cliente generico degli impianti
    public static Account getInstallatoreGenerico(){

        return [Select Id, Name
                From Account
                Where Z_IDCliente__c = :Cost.CLINONACRM
                        and Z_Macrocategoria__c = 'CFI'];  // Cli 7777-001
    }
    //
    
    //23/01/2024:ABorsani:added to avoid OwnerId null on account for BICSWT-1446 CREAZIONE CLIENTE
    public static void initAccOwner(Account acc, List<User> listUs){
        
        if(!listUs.isEmpty()){
            acc.OwnerId = listUs[0].Id;
        }
    }
    //

}