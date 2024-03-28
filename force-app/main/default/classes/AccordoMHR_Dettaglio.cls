/**
*  Autore:      Andrea Borsani
*  Data creazione: 05/10/2015
*  Descrizione:  Gestisce l'inserimento e la modifica dei dettagli dell'AccordoMHR
*  Ultima Modifica: 24/01/17
*  Classe di Test: Test_AccordiMHR,Test_Progetto_Classi
**/
global class AccordoMHR_Dettaglio {

  public Z_AccordoMHR__c accMHR     {get; set;}
  public List<DotazAccordo> listDotaz  {get; set;}
  public List<ContribAccordo> listContrib  {get; set;}

  Id accMHRId;
  public boolean isValid        {get; set;}
  public boolean isEditable      {get; set;}
  public String  tipoAcc {get; set;}


  public Enum ObblPrefix  {CAP, PRED}

  boolean isFirstLoad = true;

  String msgErrField = 'Selezionare la voce oppure rimuovere il valore';

  Utility__c utCS = Utility__c.getInstance();

  public AccordoMHR_Dettaglio(ApexPages.StandardController stdCtrl){

    try{

      isValid   = true;
      isEditable   = true;
      listDotaz   = new List<DotazAccordo>();
      listContrib = new List<ContribAccordo>();
      accMHRId   = stdCtrl.getId();

      reloadAccordo();

    }catch(Exception e){

      isValid = false;
      SystemMessage.MessageError(e);
    }
  }

  public void salva(){

    //Lista delle dotazioni nuove da utilizzarsi in caso di rollback
    List<DotazAccordo> listDotazNew = new List<DotazAccordo>();

    //Lista contributi nuovi da utilizzarsi in caso di rollback
    List<ContribAccordo> listContrNew = new List<ContribAccordo>();

    Savepoint sp;
    boolean stopSave = false;
    try{

      sp = Database.setSavepoint();
      update accMHR;

      //******* DOTAZIONI MHR ********

      //Lista dotazioni da inserire/aggiornare
      List<Z_DotazAccordoMHR__c> listDotUpsert = new List<Z_DotazAccordoMHR__c>();

      //Lista dotazioni da rimuovere
      List<Z_DotazAccordoMHR__c> listDotDel = new List<Z_DotazAccordoMHR__c>();

      Z_DotazAccordoMHR__c tmpDotaz;
      for(DotazAccordo dotazCust: listDotaz){

        tmpDotaz = dotazCust.dotaz;
        if(dotazCust.selected){

          if(tmpDotaz.Id==null)
            listDotazNew.add(dotazCust);

          listDotUpsert.add(tmpDotaz);
        }else{

          if(tmpDotaz.Id!=null)
            listDotDel.add(tmpDotaz);
          else{

            //Verifico se sia stato valorizzato un campo: blocco creazione

            /*
            Map<String, Object> mapLineFields = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(tmpDotaz));
            mapLineFields.remove('attributes');
            if(!mapLineFields.isEmpty())*/
            if(String.isNotBlank(tmpDotaz.Z_Note__c)){

              tmpDotaz.Z_Note__c.addError(msgErrField);
              stopSave = true;
            }

            if(String.isNotBlank(tmpDotaz.Z_OpzioneFunz__c)){
              tmpDotaz.Z_OpzioneFunz__c.addError(msgErrField);
              stopSave = true;
            }
          }
        }
      }

      //******* CONTRIBUTI MHR ********
      //Lista inserimento/aggiornamento contributi MHR
      List<Z_ContributoMHR__c> listContrUpsert = new List<Z_ContributoMHR__c>();

      //Lista contributi da rimuovere
      List<Z_ContributoMHR__c> listContrDel = new List<Z_ContributoMHR__c>();

      Z_ContributoMHR__c tmpContrib;
      for(ContribAccordo contribCust: listContrib){

        tmpContrib = contribCust.contrib;

        if(contribCust.selected){

          if(tmpContrib.Id==null)
            listContrNew.add(contribCust);

          listContrUpsert.add(tmpContrib);
        }else{

          if(tmpContrib.Id!=null)
            listContrDel.add(tmpContrib);
          else{

            //Verifico se sia stato valorizzato un campo: blocco creazione
            /*Map<String, Object> mapLineFields = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(tmpContrib));
            mapLineFields.remove('attributes');
            if(!mapLineFields.isEmpty())*/
            if(String.isNotBlank(tmpContrib.Z_Note__c)){
              tmpContrib.Z_Note__c.addError(msgErrField);
              stopSave = true;
            }

            if(tmpContrib.Z_Data__c!=null){
              tmpContrib.Z_Data__c.addError(msgErrField);
              stopSave = true;
            }

            if(tmpContrib.Z_Importo__c!=null){
              tmpContrib.Z_Importo__c.addError(msgErrField);
              stopSave = true;
            }

          }
        }
      }

      if(!stopSave){

        if(!listDotUpsert.isEmpty())
        upsert listDotUpsert;

        if(!listDotDel.isEmpty())
          delete listDotDel;

        if(!listContrUpsert.isEmpty())
          upsert listContrUpsert;

        if(!listContrDel.isEmpty())
          delete listContrDel;

        reloadAccordo();

        SystemMessage.MessageConfirm('Salvataggio avvenuto con successo');
      }
    }catch(Exception e){

      if(sp!=null){
        Database.rollback(sp);

        system.debug('$$$ e '+e);

        //Ripristino dotazioni appena inserite per consentire nuovo salvataggio
        for(DotazAccordo dotazCust: listDotazNew)
          if(dotazCust.dotaz.Id!=null)  //Non si clona il record andato in errore perché altrimenti non si vede il messaggio
            dotazCust.dotaz = dotazCust.dotaz.clone(false, false);

        //Ripristino contributi appena inseriti per consentire nuovo salvataggio
        for(ContribAccordo contribCust: listContrNew)
          if(contribCust.contrib.Id!=null)  //Non si clona il record andato in errore perché altrimenti non si vede il messaggio
            contribCust.contrib = contribCust.contrib.clone(false, false);
      }

      SystemMessage.MessageError(e);
    }
  }

  void reloadAccordo(){

    listDotaz.clear();
    listContrib.clear();

    //Estrazione accordo,dotazioni e contributi inseriti
    accMHR = [select id, Name, Z_Stato__c, Z_Account__c, Z_Account__r.name, Z_DataCreazione__c,
            Z_Progetto__c, Z_Progetto__r.Name, Z_DataConsegnaAbitaz__c, Z_DataEffOrdMat__c,
            Z_DataStimOrdMat__c, Z_FirmaAccordo__c, Z_In_Trattativa__c, Z_Numero_Unit__c, Z_Codice__c,
            Z_SerieCivile__c,Z_Descrizione__c, Z_srl_RagSoc__c, Z_srl_Indirizzo__c,
            Z_srl_CAP__c, Z_srl_Loc__c, Z_srl_Prov__c,Z_srl_NumCiv__c, Z_ObblighiBT__c,
            Z_Tipo_Accordo__c,
            //TrimPrevPrimoOrdine__c,
            //Estrazione dotazioni
            (Select Id, Z_AccordoMHR__c, Z_Capitolato__c, Z_Predisp__c, Z_Note__c,
                   Z_Funzione__c, Z_OpzioneFunz__c
             From DotazAccordoMHR__r),

            //Estrazione contributi
            (Select id, Z_Tipo__c, Z_Data__c, Z_Note__c, Z_Importo__c
             from ContributiMHR__r)
        from Z_AccordoMHR__c
        where id= :accMHRId];

        tipoAcc = accMHR.Z_Tipo_Accordo__c;

    /* Roberto 2017/01/13
    if(accMHR.Z_Numero_Unit__c==null){
      SystemMessage.messageWarning('Specificare un valore per "'+ Z_AccordoMHR__c.Z_Numero_Unit__c.getDescribe().getLabel() +'" presente sul '+
                      Z_AccordoMHR__c.sObjectType.getDescribe().getLabel()+
                      ', prima di procedere con la compilazione.');
      isValid = false;
      return;
    }
    */

    if((accMHR.Z_Stato__c==Util_AccordoMHR.STAGE_InApprov ||
        accMHR.Z_Stato__c==Util_AccordoMHR.STAGE_Revocato ||
        accMHR.Z_Stato__c==Util_AccordoMHR.STAGE_AcqNoFirma || // 20/04/2017 per gestione Stato Acquisito senza firma
        accMHR.Z_Stato__c==Util_AccordoMHR.STAGE_Acquisito ) && !utCS.Z_AdminMKO__c){
      isEditable = false;
      SystemMessage.messageInfo('Modalità in sola lettura');
    }

    //Raggruppamento dotazioni per facilitare la composizione della tabella da compilare
    Map<String, Z_DotazAccordoMHR__c> mapDotaz = new Map<String, Z_DotazAccordoMHR__c>();
    for(Z_DotazAccordoMHR__c dotaz: accMHR.DotazAccordoMHR__r)
      if(dotaz.Z_Funzione__c!=null)
        mapDotaz.put(dotaz.Z_Funzione__c.toLowerCase(), dotaz);

    //Estrazione elenco dotazioni disponibili
    String val, valLC;
    Z_DotazAccordoMHR__c tmpDotaz;

    for(PicklistEntry pe: Z_DotazAccordoMHR__c.Z_Funzione__c.getDescribe().getPicklistValues())
      if(pe.isActive()){

        val   = pe.getValue();
        valLC   = val.toLowerCase();

        if(mapDotaz.containsKey(valLC)){  //Dotazione inserita in precedenza

          tmpDotaz =   mapDotaz.get(valLC);
          listDotaz.add(new DotazAccordo(tmpDotaz, (tmpDotaz.Id!=null), val.endsWithIgnoreCase('_'+ObblPrefix.CAP.Name())));

        }else{              //Dotazione nuova o non selezionata in precedenza
          tmpDotaz = new Z_DotazAccordoMHR__c(Z_Funzione__c  = val,
                              Z_Capitolato__c = val.endsWithIgnoreCase('_'+ObblPrefix.CAP.Name()),
                              Z_Predisp__c   = val.endsWithIgnoreCase('_'+ObblPrefix.PRED.Name()),
                              Z_AccordoMHR__c  = accMHRId
                              );

          listDotaz.add(new DotazAccordo(tmpDotaz, tmpDotaz.Z_Capitolato__c, tmpDotaz.Z_Capitolato__c));
        }
      }

    //Raggruppamento contributi per facilitare la composizione della tabella da compilare
    Map<String, Z_ContributoMHR__c> mapContrib = new Map<String, Z_ContributoMHR__c>();
    for(Z_ContributoMHR__c contrib: accMHR.ContributiMHR__r)
      if(contrib.Z_Tipo__c!=null)
        mapContrib.put(contrib.Z_Tipo__c.toLowerCase(), contrib);

    //Estrazione elenco contributi disponibili
    Z_ContributoMHR__c tmpContrib;
    for(PicklistEntry pe: Z_ContributoMHR__c.Z_Tipo__c.getDescribe().getPicklistValues())
      if(pe.isActive()){

        val   = pe.getValue();
        valLC   = val.toLowerCase();

        if(mapContrib.containsKey(valLC))  //Contributo inserita in precedenza

          tmpContrib =   mapContrib.get(valLC);
        else              //Contributo nuovo o non selezionato in precedenza
          tmpContrib = new Z_ContributoMHR__c(Z_Tipo__c  = val,
                              Z_AccordoMHR__c  = accMHRId
                              );

        listContrib.add(new ContribAccordo(tmpContrib));
      }

  }

  public class DotazAccordo{

    public Z_DotazAccordoMHR__c dotaz   {get; set;}
    public boolean selected        {get; set;}

    public boolean isDefault      {get; set;}

    public DotazAccordo(Z_DotazAccordoMHR__c dotaz, boolean selected, boolean isDefault){

      this.dotaz     = dotaz;
      this.isDefault   = isDefault;
      this.selected   = selected;
    }
  }

  public class ContribAccordo{

    public Z_ContributoMHR__c contrib  {get; set;}
    public boolean selected        {get; set;}
    public boolean isLogo        {get; set;}
    public Boolean isCoMkt        {get; set;}

    public ContribAccordo(Z_ContributoMHR__c contrib){

      this.contrib = contrib;
      isLogo = false;
      isCoMkt = false;
      selected = (contrib.Id!=null);

      if (contrib.Z_Tipo__c == Util_AccordoMHR.ContrUtilLogo) {
         this.contrib.Z_Note__c = Util_AccordoMHR.DescrUtilLogo ;
         isLogo = true;
         selected = true;
      }

      if( contrib.Z_Tipo__c == Util_AccordoMHR.COntrCoMkt) {
        isCoMkt = true;
      }
    }
  }

  //Invoca un processo di approvazione che sblocca il record
  webservice static String AnnullaAppr(Id idAmhr)
  {
    String retVal = null;
    try{
      //Recupero le informazioni dell'accordo
        Z_AccordoMHR__c aMhr = [select id,Z_Stato__c
                        from Z_AccordoMHR__c where id = :idAmhr for update];

        // Roberto 05/12/2018 - per lasciare invariata la data di acquisizione quando lo stato è
        // Acquisito e viene richiesta l'approvazione.
        if(aMhr.Z_Stato__c != 'Acquisito') {
        	aMhr.Z_Data_Acquisizione__c = null;
        }
        aMhr.Z_Stato__c = 'Bozza';
        update aMhr;

      }catch(Exception e){
        retVal =  SystemMessage.getWellFormedMessage(e);
      }

    return retVal;
  }

  //Invoca un processo di revoca
  webservice static String Revoca(Id idAmhr)
  {
    String retVal = null;
    try{

      	//Recupero le informazioni dell'accordo
        Z_AccordoMHR__c aMhr = [select id,Z_Stato__c
                        from Z_AccordoMHR__c where id = :idAmhr for update];

       	system.debug('BOBH2O - IN REVOCA after  Select');

        aMhr.Z_Stato__c = 'Revocato';
        aMhr.Z_Data_Revoca__c = date.today();
        aMhr.Z_Data_Acquisizione__c = null;

        update aMhr;
      }catch(Exception e){
      	retVal =  SystemMessage.getWellFormedMessage(e);
      }

    return retVal;
  }

  //Invoca un processo di revoca
  webservice static String Ripristina(Id idAmhr)
  {
    String retVal = null;
    try{

      	//Recupero le informazioni dell'accordo
        Z_AccordoMHR__c aMhr = [select id,Z_Stato__c
                        from Z_AccordoMHR__c where id = :idAmhr for update];

       	system.debug('BOBH2O - IN REVOCA after  Select');

        aMhr.Z_Stato__c = 'Bozza';
        aMhr.Z_Data_Revoca__c = null;
        aMhr.Z_Data_Acquisizione__c = null;

        update aMhr;
      }catch(Exception e){
      	retVal =  SystemMessage.getWellFormedMessage(e);
      }

    return retVal;
  }
}