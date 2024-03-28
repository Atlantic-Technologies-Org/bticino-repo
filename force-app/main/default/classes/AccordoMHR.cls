/**
*   Autore:         Andrea Borsani
*   Data creazione: 14/10/2015
*   Descrizione:    Contiene i metodi relativo ai trigger degli Accordi My Home Ready
*   Classe di Test: Test_AccordiMHR,Test_Progetto_Classi
**/
public class AccordoMHR {

    public static void generaCodice(List<Z_AccordoMHR__c> listNew){

        integer yearToday= date.today().year();

        Id currUserId = UserInfo.getUserId();
        Set<Id> setUserId= new Set<Id>{currUserId};

        //Estrazione codice region utente e codice FTC per il titolare dell'accordo
        //26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendita
        Map<Id, User> mapUsers = new Map<Id, User>([select id, Z_Cod_FTC_RM__c, ProfileId, Z_Area__c //,Z_Region_Utente__c
                                                    from User
                                                    where id in:setUserId]);

        Utility__c utCS = Utility__c.getInstance();

        Id userId;
        Map<String, List<Z_AccordoMHR__c>> mapAccUser = new Map<String, List<Z_AccordoMHR__c>>();
        String accordKey;
        User tmpUser;
        List<String> listAccordKey = new List<String>();

        for(Z_AccordoMHR__c accMHR: listNew){

            //Rilevamento amministratore MKO
            tmpUser = mapUsers.get(currUserId);

            if(utCS.Z_AdminMKO__c) //MKO-AAAA-###

                accordKey = 'MKO-'+yearToday;
            else    //RXX-AAAA-###-FTC

                //26/06/2018:ABorsani:sostituzione campo Z_Region_Utente__c con Z_Area__c CRM-1073: nuova org vendit
                //accordKey = tmpUser.Z_Region_Utente__c+'-'+ tmpUser.Z_Cod_FTC_RM__c+'-'+yearToday;
                accordKey = tmpUser.Z_Area__c+'-'+ tmpUser.Z_Cod_FTC_RM__c+'-'+yearToday;

            accordKey = accordKey.toLowerCase()+'-';
            listAccordKey.add(accordKey+'%');

            if(!mapAccUser.containsKey(accordKey))
                mapAccUser.put(accordKey, new List<Z_AccordoMHR__c>{accMHR});
            else
                mapAccUser.get(accordKey).add(accMHR);

        } //for(Z_AccordoMHR__c accMHR: listNew)

        //Determinazione codice sequenziale per le chiavi
        Map<String, integer> mapAccordVers = new Map<String, integer>();
        String accordName;
        integer pos, num, maxVersNum;

        system.debug('$$$ mapAccUser.keySet() '+mapAccUser.keySet());
        for(Z_AccordoMHR__c accMHR: [select id, Z_Codice__c
                                     from Z_AccordoMHR__c
                                     where Z_Codice__c like :listAccordKey]){

            pos         = accMHR.Z_Codice__c.lastIndexOf('-');
            accordName  = accMHR.Z_Codice__c.substring(0,pos+1).toLowerCase();

            system.debug('$$$ accordName '+accordName);
            try{
                system.debug('$$$ accMHR.Z_Codice__c.substring(pos+1) '+accMHR.Z_Codice__c.substring(pos+1));
                num = integer.valueOf(accMHR.Z_Codice__c.substring(pos+1));
            }catch(Exception e){
                num = 0;
            }

            if(!mapAccordVers.containsKey(accordName))
                mapAccordVers.put(accordName, num);
            else{

                maxVersNum = mapAccordVers.get(accordName);
                if(num>maxVersNum)
                    mapAccordVers.put(accordName, num);
            }
        } //for(Z_AccordoMHR__c accMHR:

        //Applicazione codice progressivo
        for(String key: mapAccUser.keySet()){

            maxVersNum = (mapAccordVers.containsKey(key)? mapAccordVers.get(key):0);
            system.debug('$$$ maxVersNum '+maxVersNum+' - key '+key);
            accordKey = key.ToUpperCase();
            for(Z_AccordoMHR__c accMHR: mapAccUser.get(key)){

                maxVersNum++;
                accMHR.Z_Codice__c = accordKey + StringUtilities.Pad(''+maxVersNum, '0', 3, true);
            }
        } //for(String key:

    }

    public static void setNumeroUnita(List<Z_AccordoMHR__c> listNew){
        // Dichiaro la mappa perchè si possono avere più accordi MHR per un lavoro
        // la mappa ha come chive ID del lavoro e come valor l'accordo MMH
        Map<String, List<Z_AccordoMHR__c>> mapAccLav = new Map<String, List<Z_AccordoMHR__c>>();
        String lavoroID;
        List<Z_AccordoMHR__c> listAccordKey = new List<Z_AccordoMHR__c>();

        // Scorro la lista degli accordi passati dal trigger
        for(Z_AccordoMHR__c accMHR: listNew){
            // Recupero ID del lavoro
            lavoroID = accMHR.Z_Progetto__c;
            // Verifico esistenza dell'id lavoro nella mappa
            if(!mapAccLav.containsKey(lavoroID))
                // se non esiste aggiungo ID lavoro e il relativo Accordo MHR
                mapAccLav.put(lavoroID, new List<Z_AccordoMHR__c> {accMHR});
            else{
                // Se esiste aggiungo l'accordo MHR alla lista presente nella mappa
                // per l'ID lavoro
                mapAccLav.get(lavoroID).add(accMHR);
            }

        }
        // Scorro tutti i progetti che sono stati mappati
        // utilizzando il il keyset che viene ritornato dalla mappa
        for(Z_Progetto__c project: [Select id,Z_Tipo_di_Opportunita__c,
                                           Z_Numero_Unit__c , Name, UnitaNonInMHR__c,
                                           Z_Dim_Cantiere__c, Z_Dim_Val_Cantiere__c,
                                           DataConsPrevAbitazioni__c
                                           // BICSWT-1256, Trimestre_primo_ordine__c
                                      from Z_Progetto__c
                                      where id = :mapAccLav.KeySet()]) {

            // Per il singolo ID lavoro, scorro tutti gli accordi
            // presenti nella lista della mappa e imposto il valore
            // delle unità abitativa
            for ( Z_AccordoMHR__c accMHR: mapAccLav.get(project.id)) {
            	// Roberto 26/09/2019 commentato perchè non esiste più il cantiere 
            	// quindi le unità abitative sono solo quelle del progetto.
                //Decimal numUnita = (project.Z_Tipo_di_Opportunita__c != ProjectUtilities.tipoProgettoCant ? project.Z_Numero_Unit__c : project.Z_Dim_Val_Cantiere__c);
                //accMHR.Z_Numero_Unit__c = numUnita;
                // Roberto 02/12/2019 accMHR.Z_Numero_Unit__c = project.Z_Numero_Unit__c;
                accMHR.Z_Numero_Unit__c = project.UnitaNonInMHR__c;
                accMHR.Z_DataConsegnaAbitaz__c = project.DataConsPrevAbitazioni__c;
                // BICSWT-1256 accMHR.TrimPrevPrimoOrdine__c = project.Trimestre_primo_ordine__c;
                //accMHR.Z_Numero_Unit__c = project.Z_Numero_Unit__c;
                accMHR.Z_Descrizione__c = project.Name;
            }
     }

    }

    public static void setSrlAccount(List<Z_AccordoMHR__c> listNew){
        // Dichiaro la mappa perchè si possono avere più accordi MHR per un lavoro
        // la mappa ha come chive ID del cliente e come valor l'accordo MMH
        Map<String, List<Z_AccordoMHR__c>> mapAccLav = new Map<String, List<Z_AccordoMHR__c>>();
        String accountID;
        List<Z_AccordoMHR__c> listAccordKey = new List<Z_AccordoMHR__c>();

        // Scorro la lista degli accordi passati dal trigger
        for(Z_AccordoMHR__c accMHR: listNew){
            // Recupero ID del account
            accountID = accMHR.Z_Account__c;
            // Verifico esistenza dell'id account nella mappa
            if(!mapAccLav.containsKey(accountID))
                // se non esiste aggiungo ID account e il relativo Accordo MHR
                mapAccLav.put(accountID, new List<Z_AccordoMHR__c> {accMHR});
            else{
                // Se esiste aggiungo l'accordo MHR alla lista presente nella mappa
                // per l'ID account
                mapAccLav.get(accountID).add(accMHR);
            }

        }
        // Scorro tutti i progetti che sono stati mappati
        // utilizzando il il keyset che viene ritornato dalla mappa
        for(Account acc: [Select Name, billingStreet, billingCity,
                                 billingPostalCode,  billingState,
                                 ADSF__HouseNumber__c
                            from Account
                           where id = :mapAccLav.KeySet()]) {

            // Per il singolo ID lavoro, scorro tutti gli accordi
            // presenti nella lista della mappa e imposto il valore
            // delle unità abitativa
            for ( Z_AccordoMHR__c accMHR: mapAccLav.get(acc.id))        {
                accMHR.Z_srl_RagSoc__c = acc.Name;
                accMHR.Z_srl_Indirizzo__c = acc.billingStreet;
                accMHR.Z_srl_CAP__c = acc.billingPostalCode;
                accMHR.Z_srl_Loc__c = acc.billingCity;
                accMHR.Z_srl_Prov__c = acc.billingState;
                accMHR.Z_srl_NumCiv__c = ((acc.ADSF__HouseNumber__c != '' || acc.ADSF__HouseNumber__c != null) ? acc.ADSF__HouseNumber__c : '');
            }
     }

    }

    // 20/04/2017 Roberto
    // Per gestione Stato "Acquisito senzas Firma£"
    public static void setStatoSenzaFirma(List<Z_AccordoMHR__c> listNew){

        for(Z_AccordoMHR__c accMHR: listNew){
            // Verifico lo stato dell'accordo é ACQUISITO
            // e il flag firma é FALSE, allora imposto lo stato
            // in ACQUISITO SENZA FIRMA
            if (accMHR.Z_Stato__c == Util_AccordoMHR.STAGE_Acquisito && !accMHR.Z_FirmaAccordo__c) {
                accMHR.Z_Stato__c = Util_AccordoMHR.STAGE_AcqNoFirma;
            }
        }

    }
}