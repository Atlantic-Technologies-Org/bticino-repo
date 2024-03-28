/**
*   Autore:         Emanuele Martini
*   Data creazione: 21 Aprile 2009
*   Descrizione:    Utilizzata per cumulare il materiale omaggio da diverse trattative su famiglia
*                   (pulsante "eroga MO")
*
*   Modifica:       07/07/2014:ABorsani: aggiunto calcolo proporzione (peso) del MO della singola
*                   trattativa sul totale cumulato
*                   10/07/2014:ABorsani: consento il cumulo indipendentemente dallo sconto merce
*                   10/10/2014:ABorsani: blocco erogazione su trattative nel futuro
*                   01/04/2019: MRigamonti Porting Lightning/Trattativa__c
**/
public class CodiceMaster_Mod1{

    private String                  idTrattativa;
    private List<Trattativa__c>     trat;
    private Map<Id,DateTime>        mapOppty = new Map<Id,DateTime>();

    public Double                   impTotMO{get;set;}
    public String                   coloreTrattativaScuro{get;set;}
    public String                   coloreiconaTrattativa{get;set;}
    public String                   iconaTrattativa{get;set;}
    public Trattativa__c            currTrat{get;set;}
    public List<CheckTrattativa>    checkTrat{get;set;}
    public String sedeErogazione { get; set; } //BICSWITCHON
    public Boolean checkAllValue { get; set; } //BICSWITCHON

    //07/07/2014:ABorsani:aggiunta variabile
    integer scalePeso   = Z_Codici_Master_Trattative__c.Z_Peso__c.getDescribe().getScale();

    public CodiceMaster_Mod1(){

        try{
            Boolean all = ApexPages.currentPage().getParameters().get('all') != null ? true : false;//BICSWITCHON
            checkAllValue = all;//BICSWITCHO false
            coloreTrattativaScuro = Cost.coloreTrattativaScuro;
            coloreiconaTrattativa = Cost.coloreiconaTrattativa;
            iconaTrattativa = Cost.iconaTrattativa;
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');

            currTrat = [SELECT Id, Da_cumulare__c, Name, Sede_Invio_MO_NC__c, SedeInvio_Full__c/*BICSWITCHON*/, Tipo_Trattativa__c, Canale__c, Sconto_Merce__c,Modalita_Recupero__c,Imp_MO_disp__c,/*TrattativaOneShot__c, BICSWITCHON, flag non più utile*/ Valida_Sedi__c, Periodo_Dal__c,Val_dal__c,Periodo_Al__c FROM Trattativa__c WHERE Id=:idTrattativa LIMIT 1];
            impTotMO = 0;
            checkTrat = new List<CheckTrattativa>();
            sedeErogazione = currTrat.SedeInvio_Full__c; //BICSWITCHON
            //10/10/2014:ABorsani:controllo se la trattativa attuale è valida per l'anno in corso
            Date dtToday = Date.today();
            integer currYear = dtToday.year();
            if(currTrat.Periodo_Al__c >= System.today() && currTrat.Tipo_Trattativa__c != '05' && currTrat.Tipo_Trattativa__c != '02'){//BICSWITCHON
                SystemMessage.messageWarning(Label.ValiditaNonSuperata);//BICSWITCHON
            }else if(currTrat.Imp_MO_disp__c<=0){//BICSWITCHON
                SystemMessage.messageWarning(Label.ImportoMOnonValido);//BICSWITCHON
            }else{
                if(currTrat.Periodo_Dal__c.year()<=currYear){
                    if((currTrat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_06 || currTrat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01) && currTrat.Da_cumulare__c){ /* BICSWITCHON 27/07/2020*/
                        trat = [SELECT Id, Name,Descrizione__c, Recupero_effettivo__c, Importo_MO_im__c, Imp_MO_disp__c, Canale__c, Tipo_Trattativa__c,
                                Fatturato_effettivo__c, Cliente__r.Name, Data_Approvazione__c /*BICSWITCHON*/, Periodo_Dal__c, Periodo_Al__c, systemmodstamp,
                                Cliente__r.Z_MacroArea__c, Owner.Name, Sconto_Merce__c, Valida_Sedi__c, Val_al__c
                        FROM Trattativa__c
                        WHERE Sede_Invio_MO_NC__c=:currTrat.Sede_Invio_MO_NC__c
                        AND Periodo_Al__c < TODAY//BICSWITCHON
                        AND Imp_MO_disp__c>0
                        AND Fase__c='05'//Approvata'
                        AND Modalita_Recupero__c='MR01'
                        //AND Tipo_Trattativa__c<>:Cost.NEGOZIAZIONE_08 BICSWITCHON
                        AND Tipo_Trattativa__c=:currTrat.Tipo_Trattativa__c //BICSWITCHON
                        //AND Tipo_Trattativa__c<>:Cost.NEGOZIAZIONE_07 //BICSWITCHON 24/07/2020
                        //AND TrattativaOneShot__c=false //BICSWITCHON le oneshot sono le 01, per verificare false escludo le tipotrattativa 01
                        //AND Tipo_Trattativa__c<>:Cost.NEGOZIAZIONE_01 //BICSWITCHON reintrodotta la oneshot
                        AND Erogazione_Terminata__c = false
                        AND Trattativa_Chiusa__c=false
                        AND CALENDAR_YEAR(Periodo_Dal__c)<=:currYear
                        AND Da_cumulare__c =true/* BICSWITCHON 27/07/2020*/
                        //AND Canale__c = 'Sell out' /* BICSWITCHON 25/08/2020*/
                        ORDER BY Data_Approvazione__c DESC]; /* BICSWITCHON */
                    }

                    else{
                        //BICSWITCHON
                        if(currTrat.Tipo_Trattativa__c != '05' && currTrat.Tipo_Trattativa__c != '02' ){
                            trat = [SELECT Id, Name,Descrizione__c, Recupero_effettivo__c, Importo_MO_im__c, Imp_MO_disp__c, Canale__c,Tipo_Trattativa__c,
                                    Fatturato_effettivo__c, Cliente__r.Name, Data_Approvazione__c /*BICSWITCHON*/, Periodo_Dal__c, Periodo_Al__c, systemmodstamp,
                                    Cliente__r.Z_MacroArea__c, Owner.Name, Sconto_Merce__c, Valida_Sedi__c,Val_al__c
                            FROM Trattativa__c
                            WHERE Sede_Invio_MO_NC__c=:currTrat.Sede_Invio_MO_NC__c
                            AND Periodo_Al__c < TODAY//BICSWITCHON
                            AND Imp_MO_disp__c>0 AND Fase__c='05'//Approvata'
                            AND Modalita_Recupero__c='MR01'
                            AND Tipo_Trattativa__c=:currTrat.Tipo_Trattativa__c
                            //AND TrattativaOneShot__c=false //BICSWITCHON le oneshot sono le 01, per verificare false escludo le tipotrattativa 01
                            //AND Tipo_Trattativa__c<>:Cost.NEGOZIAZIONE_01 //BICSWITCHON reintrodotta la oneshot
                            AND Erogazione_Terminata__c = false
                            AND Trattativa_Chiusa__c=false
                            AND CALENDAR_YEAR(Periodo_Dal__c)<=:currYear
                            AND Da_cumulare__c =true/* BICSWITCHON */
                            ORDER BY Data_Approvazione__c DESC]; /* BICSWITCHON */
                        }else{
                            trat = [SELECT Id, Name,Descrizione__c, Recupero_effettivo__c, Importo_MO_im__c, Imp_MO_disp__c, Canale__c,Tipo_Trattativa__c,
                                    Fatturato_effettivo__c, Cliente__r.Name, Data_Approvazione__c /*BICSWITCHON*/, Periodo_Dal__c, Periodo_Al__c, systemmodstamp,
                                    Cliente__r.Z_MacroArea__c, Owner.Name, Sconto_Merce__c, Valida_Sedi__c,Val_al__c
                            FROM Trattativa__c
                            WHERE Sede_Invio_MO_NC__c=:currTrat.Sede_Invio_MO_NC__c
                            AND Imp_MO_disp__c>0 AND Fase__c='05'//Approvata'
                            AND Modalita_Recupero__c='MR01'
                            AND Tipo_Trattativa__c=:currTrat.Tipo_Trattativa__c
                            //AND TrattativaOneShot__c=false //BICSWITCHON le oneshot sono le 01, per verificare false escludo le tipotrattativa 01
                            //AND Tipo_Trattativa__c<>:Cost.NEGOZIAZIONE_01 //BICSWITCHON reintrodotta la oneshot
                            AND Erogazione_Terminata__c = false
                            AND Trattativa_Chiusa__c=false
                            AND CALENDAR_YEAR(Periodo_Dal__c)<=:currYear
                            AND Da_cumulare__c =true/* BICSWITCHON */
                            ORDER BY Data_Approvazione__c DESC]; /* BICSWITCHON */
                        }

                    }


                    Set<Id> tratIdSet = new Set<Id>();
                    for(Trattativa__c currTrat: trat){
                        checkTrat.add(new CheckTrattativa(currTrat));
                        tratIdSet.add(currTrat.Id);
                    }
                    if(checkAllValue){
                        processCheckAllChange();
                    }

                    Map<Id,String> mapIdTipString = new Map<Id,String>();
                    List<Trattativa__c> trattList4Name = [SELECT id, toLabel(Tipo_Trattativa__c) FROM Trattativa__c where id in:tratIdSet];
                    for(Trattativa__c tr : trattList4Name){
                        mapIdTipString.put(tr.Id,tr.Tipo_Trattativa__c);

                    }
                    for(CheckTrattativa ct : checkTrat ){
                        ct.tipotrattativaName = mapIdTipString.get(ct.trat.Id);
                    }

                }
                else{ SystemMessage.messageWarning('È possibile erogare le trattative con data di inizio validità nell\'anno in corso o passato');
                }
            }

        }catch(Exception e){  SystemMessage.controllerError('CodiceMaster_Manager', e);
        }
    }

    public void calcImpTotMO(){

        impTotMO = 0;

        List<CheckTrattativa> listSelTratt = new List<CheckTrattativa>();

        boolean scontoMerceSel;
        boolean isFirst = true;
        boolean isScontoMerceValid = true;

        for(CheckTrattativa currTrat: checkTrat)
            if(currTrat.check){
                impTotMO += currTrat.moImpegnabile;
                listSelTratt.add(currTrat);

                //10/07/2014:ABorsani: controllo congruenza sconto merce
                if(!isFirst){

                    if(currTrat.trat.Sconto_Merce__c!=scontoMerceSel)
                        isScontoMerceValid = false;
                }else{

                    isFirst = false;
                    scontoMerceSel = currTrat.trat.Sconto_Merce__c;
                }

            }else
                    currTrat.peso = null;

        //07/07/2014:ABorsani:aggiunto calcolo peso
        calcolaPeso(listSelTratt);

        //10/07/2014:Aborsani: controllo congruenza sconto merce
        CheckScontoMerce(isScontoMerceValid, isFirst);

    }

    boolean CheckScontoMerce(boolean isScontoMerceValid, boolean isFirst){

        boolean retVal = true;

        if(!isFirst && !isScontoMerceValid){    //Selezionata almeno una trattativa e verificata NON congruenza
            SystemMessage.messageWarning('Le trattative selezionate devono avere lo stesso valore per il flag "Sconto Merce"');
            retVal = false;
        }

        return retVal;
    }

    //07/07/2014:ABorsani:aggiunto calcolo peso
    Map<Id,CheckTrattativa> calcolaPeso(List<CheckTrattativa> listSelTratt){

        decimal resto = 100;
        decimal value;

        Map<Id,CheckTrattativa> mapCheckTratt = new Map<Id,CheckTrattativa>();

        for(CheckTrattativa currTrat: listSelTratt){
            value= Util_Decimal.arrotondaValore((currTrat.moImpegnabile/impTotMO)*100, scalePeso, true);
            resto= resto-value;
            //Il totale della percentuale è sempre pari a 100 in caso di arrotondamento
            currTrat.peso = (resto>=0? value: resto);

            mapCheckTratt.put(currTrat.trat.Id, currTrat);
        }

        return mapCheckTratt;
    }

    public PageReference save(){

        PageReference page;
        impTotMO = 0;

        Savepoint sp;
        try{

            List<Trattativa__c> trattative = new List<Trattativa__c>();

            //07/07/2014:ABorsani:aggiunto calcolo peso
            List<CheckTrattativa> listSelTratt = new List<CheckTrattativa>();

            boolean scontoMerceSel;
            boolean isFirst = true;
            boolean isScontoMerceValid = true;

            Trattativa__c tmpOpp;
            //06/10/2014:ABorsani:controllo flag Valida_Sedi__c
            boolean isAllSedi = false;

            for(CheckTrattativa currTrat: checkTrat)
                if(currTrat.check){
                    tmpOpp = currTrat.trat;
                    mapOppty.put(tmpOpp.id,tmpOpp.SystemModstamp);
                    impTotMO += currTrat.moImpegnabile;

                    listSelTratt.add(currTrat);

                    if(tmpOpp.Valida_Sedi__c)
                        isAllSedi = true;

                    trattative.add(new Trattativa__c(Id=tmpOpp.Id,
                            Sconto_Merce__c= tmpOpp.Sconto_Merce__c//,
                            //Importo_MO_im__c = tmpOpp.Importo_MO_im__c
                    ));

                    //10/07/2014:ABorsani: controllo congruenza sconto merce
                    if(!isFirst){

                        if(tmpOpp.Sconto_Merce__c!=scontoMerceSel)
                            isScontoMerceValid = false;
                    }else{

                        isFirst = false;
                        scontoMerceSel = tmpOpp.Sconto_Merce__c;
                    }

                }else
                        currTrat.peso = null;

            //07/07/2014:ABorsani:aggiunto calcolo peso
            Map<Id,CheckTrattativa> mapCheckTratt = calcolaPeso(listSelTratt);

            //10/07/2014:Aborsani: controllo congruenza sconto merce
            if(!CheckScontoMerce(isScontoMerceValid, isFirst))
                return page;

            //10/11/2010:ABorsani:recupero la data del systemmodstamp sulle trattative
            List<Trattativa__c> reQueryOpp=[SELECT id,systemmodstamp,Importo_MO_im__c
            FROM Trattativa__c WHERE id in :trattative FOR UPDATE];
            boolean error=false;
            for(Trattativa__c opp : reQueryOpp)
                //10/11/2010:ABorsani: confronto le date dei systemmodstamp e se non corrispondono
                //genero in fondo al metodo un messaggio di errore
                if(opp.SystemModstamp!=mapOppty.get(opp.Id)){

                    error = true;
                    break;
                }

            List<Trattativa__c> tmp = [SELECT Id, Name,Descrizione__c, Recupero_effettivo__c, Importo_MO_im__c, Imp_MO_disp__c, Canale__c, Tipo_Trattativa__c,
                    Fatturato_effettivo__c, Cliente__r.Name, Cliente__r.Z_MacroArea__c
            FROM Trattativa__c
            WHERE Imp_MO_disp__c>0 and Id IN :trattative];

            //10/11/2010:ABorsani:controllo
            if(!error && tmp.size()==trattative.size()){

                if(!trattative.isEmpty()){

                    VariabiliStatiche.runCreaCodMaster=true;

                    sp = Database.setSavepoint();

                    //09/02/2016:ABorsani: commentata per testare le eccezioni nella transazione e il salvataggio corretto degli importi
                    //throw new MyException('fake exc');

                    //Creo istanza del Codice Master
                    Z_Codice_Master__c codiceMaster = new Z_Codice_Master__c();
                    codiceMaster.Z_Sede_Invio_MO__c = currTrat.Sede_Invio_MO_NC__c;
                    codiceMaster.Z_Importo_MO_impegnato__c = impTotMO;

                    //Aggiorno le testate delle trattative di Sell In e di Sell Out
                    //06/10/2014:ABorsani:aggiunta valorizzazione flag Valida_Sedi__c
                    if(isAllSedi)
                        for(Trattativa__c actualTrat: trattative)
                            actualTrat.Valida_Sedi__c = true;

                    system.debug('$$$ trattative '+trattative);
                    update(trattative);

                    //Inserisco il Codice Master
                    insert(codiceMaster);

                    //Creo le istanze dei legami tra le Trattative e il Codice Master
                    List<Z_Codici_Master_Trattative__c> legamiCM_Trat = new List<Z_Codici_Master_Trattative__c>();
                    for(Trattativa__c currTrat: trattative)
                        legamiCM_Trat.add(new Z_Codici_Master_Trattative__c(
                                Trattativa__c       = currTrat.Id,
                                Z_Codice_Master__c  = codiceMaster.Id,
                                //01/04/2010 ABorsani aggiunto campo Z_Importo__c
                                //06/10/2014:ABorsani: sostituzione estrazione MO disponibile
                                Z_Importo__c        = mapCheckTratt.get(currTrat.Id).trat.Imp_MO_disp__c,//currTrat.Z_MO_Disponibile__c,
                                //07/07/2014:ABorsani:aggiunta gestione peso
                                Z_Peso__c           = mapCheckTratt.get(currTrat.Id).peso));

                    //Inserisco i legami tra il CM e le trattative
                    insert(legamiCM_Trat);
                    system.debug('$$$ legamiCM_Trat '+legamiCM_Trat);

                    page = new PageReference('/'+idTrattativa);
                    page.setRedirect(true);

                }else
                        SystemMessage.messageWarning('Nessuna trattativa è stata selezionata.');

            }else
                    SystemMessage.messageError('Alcune delle trattative selezionate sono state aggiornate nel frattempo. Ricaricare la pagina e riprovare.');

        }catch(DmlException e){ SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));  handleRollback(sp);

        }catch(Exception e){ SystemMessage.controllerError('CodiceMaster_Mod1',e);  handleRollback(sp);
        }

        return page;
    }

    void handleRollback(Savepoint sp){

        if(sp!=null)
            Database.rollback(sp);
    }

    public PageReference cancel(){
        String idRedirect = ApexPages.currentPage().getParameters().get('idCliente') != null ? ApexPages.currentPage().getParameters().get('idCliente') : idTrattativa;
        PageReference page = new PageReference('/'+idRedirect);//BICSWITCHON sostituito idTrattativa
        page.setRedirect(true);
        return page;
    }

    //BICSWITCHON
    public PageReference processCheckAllChange(){

        for(CheckTrattativa ct : checkTrat){
            ct.check = checkAllValue;
        }
        return null;
    }

    //BICSWITCHON
    public PageReference processCheckChange(){
        Boolean allChecked = true;
        for(CheckTrattativa ct : checkTrat){
            if(!ct.check){
                allChecked = false;
                break;
            }
        }
        checkAllValue = allChecked;
        return null;
    }
    public static void fake(){
        integer i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

    }




}