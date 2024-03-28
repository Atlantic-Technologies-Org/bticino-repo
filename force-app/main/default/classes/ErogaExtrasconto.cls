/**
 * Created by ftrapani on 02/09/2020.
 */

public class ErogaExtrasconto {

    private String codCliente;
    private Integer scaleSconto = Z_Righe_MDN__c.Z_Sconto_Base__c.getDescribe().getScale();
    //private Date dtToday = Date.today();
    //private Id currUserId = UserInfo.getUserId();
    private Id currTrattId;
    private Trattativa__c opp;

    public Boolean canErogazione{get; set;}
    public Decimal importoTotale{get; set;}
    public String coloreTrattativaScuro{get;set;}
    public List<Trattativa> listTratt{get; set;}
    public Trattativa__c oppExtra   {get; set;}
    public Map<String,List<Z_Righe_MDN__c>> mappaturaTrattativeExtra {get; set;}
    public Map<Id,PopolaRiga> valoriMdnMap {get; set;}
    public Id gg4ExtraId {get; set;}
    public String codiceCliente {get; set;}
    public Boolean savedOK {get; set;}
    public List<RecordType> listRt {get; set;}
    public List<Trattativa__c> trattativeErogate{get; set;}
    public string  codClienteComplete {get;set;}
    public String nomeGG {get;set;}
    public Map<Id,String> prodottoMacrofamigliaNameMap {get;set;}
    public Map<Id,String> prodottoRecordtype {get;set;}

    public Id sedeInvioExtrasconto {get;set;}
    public string areaCompetenza {get;set;}
    public String sedeErogazione { get; set; } //BICSWITCHON
    public Boolean checkAllValue { get; set; } //BICSWITCHON
    public List<MacroWrapper> MacroWrapperList { get; set; }
    public Map<Id, MacroWrapper> ProductMacroWrapperMap { get; set; }

    Map<String,List<Z_Righe_MDN__c>> trattPreviewMacrocat {get; set;}
    Map<String,List<Z_Righe_MDN__c>> trattMacrocat {get; set;}
    Map<String,List<Z_Righe_MDN__c>> trattSquadre {get; set;}
    Map<String,List<Z_Righe_MDN__c>> trattAltre {get; set;}
    List<Z_Righe_MDN__c> righeListOriginal {get; set;}
    public Map<Id,List<PopolaRiga>> valoriMdnListMap {get; set;}
    public String todayDateS {get; set;}

    //public Map<Id,PopolaRiga> valoriMdnObjMap {get; set;}
    public Map<Id,Product2> prodMap {get; set;}
    public Decimal recuperoTotale{get; set;}
    public Decimal fatturatoTotale{get; set;}
    public Boolean disableSave {get; set;}
    public Boolean refreshMacro {get; set;}

    public Map<Id,String> mapProductExtKey {get; set;}

    public ErogaExtrasconto(ApexPages.StandardController stdCtrl){
        try{
            system.debug('$$$ ErogaExtrasconto - ErogaExtrasconto: START');
            Boolean all = ApexPages.currentPage().getParameters().get('all') != null ? true : false;//BICSWITCHON
            checkAllValue = all;//false;//BICSWITCHON
            refreshMacro = false;
            savedOK = false;
            importoTotale = 0;
            canErogazione = false;
            coloreTrattativaScuro = Cost.coloreTrattativaScuro;
            listTratt = new List<Trattativa>();
            trattativeErogate = new List<Trattativa__c>();
            listRt = [SELECT Id FROM RecordType WHERE SobjectType  = 'Trattativa__c' AND Name = 'Bozza'];
            MacroWrapperList = new List<MacroWrapper>();
            recuperoTotale = 0;
            fatturatoTotale = 0;
            disableSave = false;
            mapProductExtKey = new Map<Id,String>();
            //TODO BICSWITCHON raggruppamento per macrofamiglia / squadra
            //TODO es: LG2 / LG2-101 / LG2-102 = LG (marcrofamiglia)
            //TODO es: LG2-101 / LG2-101.4 / LG2-102 = LG2-101 / LG2-102

            opp= [SELECT Id, Name, Tipo_Trattativa__c, Fase__c, Modalita_Recupero__c, Cliente__c, Cliente__r.Z_IdCliente__c, Motivo_Spesa__c, GG_Punto_Vendita__r.Name,SedeInvio_Full__c/*BICSWITCHON*/,Canale__c/*BICSWT-991*/,
                    OwnerId, Erogazione_Terminata__c, Periodo_Al__c, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Z_IdCliente__c, Sede_Invio_MO_NC__c, Sede_Invio_MO_NC__r.Name, Sede_Invio_MO_NC__r.Z_IdCliente__c, Periodo_Dal__c, Descrizione__c, Da_cumulare__c, CodiceCumulo__c, Area_Competenza__c /*BICSWITCHON*/,Val_al__c
            FROM Trattativa__c WHERE Id=:stdCtrl.getId()];

            sedeErogazione = opp.SedeInvio_Full__c;

            if(opp.Sede_Invio_MO_NC__c==null){
                SystemMessage.messageWarning(Label.ErrorSedeInvio);
            }else if(opp.Periodo_Al__c >= System.today() && opp.Tipo_Trattativa__c!='02' && opp.Tipo_Trattativa__c!='05' ){//BICSWITCHON
                SystemMessage.messageWarning(Label.ValiditaNonSuperata);//BICSWITCHON
            }else if(opp.Erogazione_Terminata__c==true) {
                SystemMessage.messageWarning(Label.ErroreFlagErogazioneTerminataTrue);
            }else{
                nomeGG =  opp.Sede_Invio_MO_NC__r.Name;
                gg4ExtraId = opp.GG_Punto_Vendita__c;
                currTrattId = opp.Id;
                sedeInvioExtrasconto = opp.Sede_Invio_MO_NC__c;
                areaCompetenza = opp.Area_Competenza__c;
                codiceCliente = opp.GG_Punto_Vendita__r.Z_IdCliente__c;

                //Controllo se la trattativa attuale è valida per l'anno in corso
                Date dtToday = Date.today();
                integer currYear = dtToday.year();
                if(!opp.Erogazione_Terminata__c) { //BICSWITCHON
                    if(opp.Da_cumulare__c){ //BICSWITCHON
                        if(opp.Periodo_Dal__c.year()<=currYear){
                            if(opp.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_06 && opp.Fase__c=='05' && opp.Modalita_Recupero__c=='MR04' && !opp.Erogazione_Terminata__c){

                                String msgAbil = ControlloAbilitazioneProfili.checkProfile(opp.Id);
                                if(String.isBlank(msgAbil)){

                                    //16/12/2015:ABorsani:estrazione codice cliente e relative sedi
                                    codCliente = opp.Sede_Invio_MO_NC__r.Z_IdCliente__c.split('-')[0];
                                    codClienteComplete = opp.Sede_Invio_MO_NC__r.Z_IdCliente__c;

                                    for(Trattativa__c tmpOpp: [SELECT Id,Name,Periodo_Dal__c, Periodo_Al__c,Cliente__c, Cliente__r.Name, Cliente__r.Z_MacroArea__c,systemmodstamp,GG_Punto_Vendita__c,
                                            GG_Punto_Vendita__r.Z_IdCliente__c, GG_Punto_Vendita__r.Name,Owner.Name, Recupero_Stimato__c, Valida_Sedi__c, Modalita_Recupero__c,Canale__c/*BICSWT-991*/,
                                            Motivo_Spesa__c, Descrizione__c, CodiceCumulo__c, Sede_Invio_MO_NC__c, Area_Competenza__c, PuntoVendita_Full__c, DettaglioRighe__c  FROM Trattativa__c
                                    WHERE Sede_Invio_MO_NC__c = :opp.Sede_Invio_MO_NC__c AND Fase__c='05'
                                    AND Periodo_Al__c < TODAY//BICSWITCHON
                                    AND Modalita_Recupero__c=:'MR04'//Extrasconto su Ordine
                                    AND Famiglia_Articolo__c = 'Famiglia'
                                    //AND Tipo_Trattativa__c='06' BICSWITCHON
                                    AND Tipo_Trattativa__c=:opp.Tipo_Trattativa__c//BICSWITCHON
                                    AND Da_cumulare__c = true /*BICSWITCHON*/
                                    AND Erogazione_Terminata__c=false AND CALENDAR_YEAR(Periodo_Dal__c)<=:currYear
                                    AND Trattativa_Extrasconto__c=null ORDER BY Descrizione__c ]){
                                        listTratt.add(new Trattativa(tmpOpp, currTrattId));
                                    }
                                    canErogazione = !listTratt.isEmpty();
                                    if(canErogazione && checkAllValue){//BICSWITCHON
                                        processCheckAllChange();
                                    }
                                }
                                else{SystemMessage.messageWarning(msgAbil);}
                            }
                            else{SystemMessage.messageWarning(Label.ErrorCriteriTrattativa);}
                        }
                        else{SystemMessage.messageWarning(Label.ErrorDate);}
                    }
                    else{SystemMessage.messageWarning(Label.ErrorCumulo);}
                }
                else{SystemMessage.messageWarning(Label.ErrorErogazione);}
            }


        }
        catch(Exception e){
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
    }

    public void calcolaImporto(){
        refreshMacro = false;
        disableSave = false;
        /*importoTotale = 0;
        for(Trattativa trat: listTratt){
            if(trat.selected){importoTotale += trat.opp.Recupero_Stimato__c;}
        }*/
        calcolaTrattativeMacro();

        generaMacroWrapperList();
    }

    public void generaMacroWrapperList(){
        if(trattPreviewMacrocat.size()>0){
            MacroWrapperList = new List<MacroWrapper>();
            for(String raggruppamentoId : trattPreviewMacrocat.keySet()) {
                CustRiga crow = new CustRiga();
                List<Z_Righe_MDN__c> righeMdnList = trattPreviewMacrocat.get(raggruppamentoId);
                for(Z_Righe_MDN__c riga :  righeMdnList){
                    popolaCalcoliRighe(riga, crow);
                    //system.debug('$$$ ErogaExtrasconto - generaMacroWrapperList: crow > ' + crow);
                }

                MacroWrapper mw = new MacroWrapper(prodMap.get(raggruppamentoId),crow);
                MacroWrapperList.add(mw);
                recuperoTotale = 0;
                fatturatoTotale = 0;
                ProductMacroWrapperMap = new Map <Id, MacroWrapper>();
                for(MacroWrapper mwr: MacroWrapperList){
                    mwr.fatturatoTarget = ((mwr.recuperoStimato/mwr.extraSconto)*100).setScale(2);
                    recuperoTotale+=mwr.recuperoStimato;
                    fatturatoTotale+=mwr.fatturatoTarget;
                    ProductMacroWrapperMap.put(mwr.productId,mwr);
                }
            }
            system.debug('$$$ ErogaExtrasconto - generaMacroWrapperList: MacroWrapperList > ' + MacroWrapperList);
        }
    }

    public void calcolaFatturato(){
        recuperoTotale = 0;
        fatturatoTotale = 0;
        disableSave = false;
        ProductMacroWrapperMap = new Map <Id, MacroWrapper>();
        Boolean blockCalcola = false;//BICSWITCHON 15/12/2020
        for(MacroWrapper mw: MacroWrapperList){//BICSWITCHON 15/12/2020
            if(mw.extraSconto==0){//BICSWITCHON 15/12/2020
                blockCalcola=true;
                break;
            }
        }
        if(blockCalcola){//BICSWITCHON 15/12/2020
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,Label.ErrorExtrscontoZero));//BICSWITCHON 15/12/2020
        }else{
            for(MacroWrapper mw: MacroWrapperList){
                mw.errorRow = false;
                system.debug('$$$ ErogaExtrasconto - calcolaFatturato: mw > ' + mw);
                Integer scaleScontoBase = Z_Righe_MDN__c.Z_Sconto_Base__c.getDescribe().getScale();
                //mw.fatturatoTarget = Util_Decimal.arrotondaValore((mw.recuperoStimato/mw.extraSconto*100), scaleScontoBase, true);
                mw.fatturatoTarget = ((mw.recuperoStimato/mw.extraSconto)*100).setScale(2);
                recuperoTotale+=mw.recuperoStimato;
                fatturatoTotale+=mw.fatturatoTarget;

                if(mw.extraSconto>mw.extraScontoMassimo){
                    mw.errorRow = true;
                    disableSave = true;
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,Label.ErrorMaxExtrasconto));
                }
                ProductMacroWrapperMap.put(mw.productId,mw);
            }
        }

    }

    public void calcolaTrattative(){
        prodottoMacrofamigliaNameMap = new Map<Id,String>();
        prodottoRecordtype=  new Map<Id,String>();
        Set<Id> trattativeSelected = new Set<Id>();

        for(Trattativa trat: listTratt){
            if(trat.selected){

                trattativeSelected.add(trat.opp.Id);
            }
        }

        mappaturaTrattativeExtra = new  Map<String,List<Z_Righe_MDN__c>>();

        Map<String,List<Z_Righe_MDN__c>> mappaturaMacro = new  Map<String,List<Z_Righe_MDN__c>>();
        Map<String,List<Z_Righe_MDN__c>> mappaturaSquadre = new  Map<String,List<Z_Righe_MDN__c>>();
        Map<String,List<Z_Righe_MDN__c>> mappaturaAltre = new  Map<String,List<Z_Righe_MDN__c>>();

        Map<Id,List<Id>> mappaturaGerarchica = new  Map<Id,List<Id>>();

        Map<Id,String> idWhoisMap = new Map<Id,String>();

        valoriMdnMap = new Map<Id,PopolaRiga>();

        righeListOriginal = [SELECT Id, Name, Z_Fatt_Target_Famiglia__c, Z_RecCumStim__c, Z_Sconto_Base__c, Z_Sconto__c, Z_Fatt_Sconto__c, Z_Fatt_Target_RR__c, Z_Rec_Stim_out__c,Z_Prodotto__r.Z_MacroFamiglia__c, Z_Prodotto__r.Z_MacroFamiglia__r.CodeAndName__c, Z_Prodotto__r.Z_Squadra__r.CodeAndName__c, Z_Prodotto__r.Z_MacroFamiglia__r.ProductCode, Z_Prodotto__r.Z_Squadra__r.ProductCode, Z_Scost_Listini__c, Z_Fatt_target_articolo__c, Z_Prodotto__c, Z_Prodotto__r.RecordType.Name, Z_Prodotto__r.Name, Z_Prodotto__r.RecordTypeId, Z_Prodotto__r.Z_Squadra__c, Z_Prodotto__r.ProductCode, Trattativa__c, Z_Codice_prodotto__c, Z_RecordType_prodotto__c,Z_GG_Rif__c, Z_Prezzo_GG_st__c, Z_Qconfezione__c, Z_QtaMinAcq__c, Z_Costo__c, Z_Sottogruppo__c, Z_Gruppo__c, Z_Squadra__c, Z_Macrofamiglia__c, Z_Squadra__r.Name, Z_Macrofamiglia__r.Name,  Z_Squadra__r.ProductCode, Z_Macrofamiglia__r.ProductCode, Z_Prodotto__r.CodeAndName__c, Z_Macrofamiglia__r.CodeAndName__c, Z_Squadra__r.CodeAndName__c, ExtId4GeneraTrattative__c, RigainExtrasconto__c, Z_Sconto_GG__c, Z_Prodotto__r.Z_Macrofamiglia__r.Name, Z_Prodotto__r.Z_Squadra__r.Name, Z_Prodotto__r.Z_MacroFamiglia__r.RecordType.Name, Z_Prodotto__r.Z_Squadra__r.RecordType.Name
        FROM Z_Righe_MDN__c WHERE Trattativa__c in :trattativeSelected];

        List<Z_Righe_MDN__c> righeMDNnAltre = new List<Z_Righe_MDN__c>();

        for (Z_Righe_MDN__c rigaMDN : righeListOriginal){

            List<Z_Righe_MDN__c> lista = new List<Z_Righe_MDN__c>();
            List<Id> listaGerarchica = new List<Id>();

            if(rigaMDN.Z_Prodotto__r.RecordType.Name == 'Macrofamiglia'){
                lista = new List<Z_Righe_MDN__c>();
                if(mappaturaMacro.keySet().contains(rigaMDN.Z_Prodotto__c)){
                    lista = mappaturaMacro.get(rigaMDN.Z_Prodotto__c);
                }
                lista.add(rigaMDN);
                mappaturaMacro.put(rigaMDN.Z_Prodotto__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__c,rigaMDN.Z_Prodotto__r.Name);
                prodottoRecordtype.put(rigaMDN.Z_Prodotto__c,rigaMDN.Z_Prodotto__r.RecordType.Name);

            } else if(rigaMDN.Z_Prodotto__r.RecordType.Name == 'Squadra'){
                lista = new List<Z_Righe_MDN__c>();

                if(mappaturaSquadre.keySet().contains(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c)){
                    lista = mappaturaSquadre.get(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c);
                }
                lista.add(rigaMDN);
                mappaturaSquadre.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.Name);
                prodottoRecordtype.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.RecordType.Name);


            } else {
                righeMDNnAltre.add(rigaMDN);
                lista = new List<Z_Righe_MDN__c>();

                //popolo per squadra
                if(mappaturaAltre.keySet().contains(rigaMDN.Z_Prodotto__r.Z_Squadra__c)){
                    lista = mappaturaAltre.get(rigaMDN.Z_Prodotto__r.Z_Squadra__c);
                }
                lista.add(rigaMDN);
                mappaturaAltre.put(rigaMDN.Z_Prodotto__r.Z_Squadra__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__r.Z_Squadra__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.Name);
                prodottoRecordtype.put(rigaMDN.Z_Prodotto__r.Z_Squadra__c,rigaMDN.Z_Prodotto__r.Z_Squadra__r.RecordType.Name);

                listaGerarchica = new List<Id>();
                if(mappaturaGerarchica.keySet().contains(rigaMDN.Z_Prodotto__r.Z_Squadra__c)){
                    listaGerarchica = mappaturaGerarchica.get(rigaMDN.Z_Prodotto__r.Z_Squadra__c);
                }
                listaGerarchica.add(rigaMDN.Z_Prodotto__c);
                mappaturaGerarchica.put(rigaMDN.Z_Prodotto__r.Z_Squadra__c,listaGerarchica);



                //popolo per macrofamiglia
                lista = new List<Z_Righe_MDN__c>();
                if(mappaturaAltre.keySet().contains(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c)){
                    lista = mappaturaAltre.get(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c);

                }
                lista.add(rigaMDN);

                mappaturaAltre.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.Name);
                prodottoRecordtype.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.RecordType.Name);

                listaGerarchica = new List<Id>();
                if(mappaturaGerarchica.keySet().contains(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c)){
                    listaGerarchica = mappaturaGerarchica.get(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c);
                }
                listaGerarchica.add(rigaMDN.Z_Prodotto__r.Z_Squadra__c);
                mappaturaGerarchica.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,listaGerarchica);
            }
        }

        trattMacrocat = new Map<String,List<Z_Righe_MDN__c>>();

        List<Z_Righe_MDN__c>  allRigheTrattativaMAcro = new List<Z_Righe_MDN__c>();
        List<Z_Righe_MDN__c>  allRigheTrattativaSquadra = new List<Z_Righe_MDN__c>();
        //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaMacro > ' + mappaturaMacro);
        //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaSquadre BEFORE > ' + mappaturaSquadre);
        //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaAltre BEFORE > ' + mappaturaAltre);
        if(mappaturaMacro.size()>0){
            for(Id macrocategoriaId : mappaturaMacro.keySet()){
                system.debug('$$$ ErogaExtrasconto - calcolaTrattative: macrocategoriaId > ' + macrocategoriaId);
                List<Z_Righe_MDN__c>  righeTrattativaMAcro = mappaturaMacro.get(macrocategoriaId);
                trattMacrocat.put(macrocategoriaId,righeTrattativaMAcro);

                //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: trattMacrocat only macrocat ' + trattMacrocat);

                if(mappaturaSquadre.keySet().contains(macrocategoriaId)){
                    system.debug('$$$ ErogaExtrasconto - calcolaTrattative: found mappaturaSquadre ' + macrocategoriaId);
                    righeTrattativaMAcro = mappaturaSquadre.get(macrocategoriaId);

                    righeTrattativaMAcro.addAll(trattMacrocat.get(macrocategoriaId));

                    trattMacrocat.put(macrocategoriaId,righeTrattativaMAcro);
                    //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: trattMacrocat add squadra ' + trattMacrocat);
                    mappaturaSquadre.remove(macrocategoriaId);
                }

                if(mappaturaAltre.keySet().contains(macrocategoriaId)){
                    system.debug('$$$ ErogaExtrasconto - calcolaTrattative: found mappaturaAltre ' + macrocategoriaId);
                    righeTrattativaMAcro = mappaturaAltre.get(macrocategoriaId);

                    righeTrattativaMAcro.addAll(trattMacrocat.get(macrocategoriaId));

                    trattMacrocat.put(macrocategoriaId,righeTrattativaMAcro);

                    mappaturaAltre.remove(macrocategoriaId);
                }
                allRigheTrattativaMAcro.addAll(righeTrattativaMAcro);
                idWhoisMap.put(macrocategoriaId,'Macrofamiglia');
            }
        }
        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: trattMacrocat > ' + trattMacrocat);

        trattSquadre = new Map<String,List<Z_Righe_MDN__c>>();

        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaSquadre AFTER > ' + mappaturaSquadre);
        if(mappaturaSquadre.size()>0) {
            for (Id squadraId : mappaturaSquadre.keySet()) {
                List<Z_Righe_MDN__c>  righeTrattativaSquadra = mappaturaSquadre.get(squadraId);
                trattSquadre.put(squadraId,righeTrattativaSquadra);
                List<Z_Righe_MDN__c> originalList = new List<Z_Righe_MDN__c> ();

                if(mappaturaAltre.keySet().contains(squadraId)){
                    righeTrattativaSquadra = mappaturaAltre.get(squadraId);
                    righeTrattativaSquadra.addAll(mappaturaSquadre.get(squadraId));
                    originalList = trattSquadre.get(squadraId);
                    originalList.addAll(righeTrattativaSquadra);
                    trattSquadre.put(squadraId,righeTrattativaSquadra);
                    mappaturaAltre.remove(squadraId);
                }
                idWhoisMap.put(squadraId,'Squadra');
                allRigheTrattativaSquadra.addAll(originalList);
            }
        }

        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: trattSquadre > ' + trattSquadre);

        //system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaGerarchica BEFORE > ' + mappaturaGerarchica);
        for(Id parentId : mappaturaGerarchica.keySet()){
            system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaGerarchica / parentId > ' + parentId);

            if(mappaturaGerarchica.get(parentId)!=null){
                for(Id childId : mappaturaGerarchica.get(parentId)){
                    system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaGerarchica / childId > ' + childId);
                    if(mappaturaGerarchica.get(childId)!=null){
                        mappaturaGerarchica.remove(childId);
                    }
                    if(mappaturaMacro.get(parentId)!=null){
                        mappaturaGerarchica.remove(parentId);
                    }
                }
            }


        }
        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaGerarchica AFTER > ' + mappaturaGerarchica);

        trattAltre= new Map<String,List<Z_Righe_MDN__c>>();
        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: mappaturaAltre AFTER > ' + mappaturaAltre);
        if(mappaturaAltre.size()>0) {
            for (Id raggruppamentoId : mappaturaAltre.keySet()) {
                if(mappaturaGerarchica.get(raggruppamentoId)!=null){
                    List<Z_Righe_MDN__c>  righeTrattativaAltre = mappaturaAltre.get(raggruppamentoId);
                    trattAltre.put(raggruppamentoId,righeTrattativaAltre);
                    idWhoisMap.put(raggruppamentoId,'other');
                }
            }
        }
        system.debug('$$$ ErogaExtrasconto - calcolaTrattative: trattAltre > ' + trattAltre);

        for(String idProduct : trattMacrocat.keySet()){
            String whoIs = idWhoisMap.get(idProduct);
            for(Z_Righe_MDN__c riga : trattMacrocat.get(idProduct)){
                PopolaRiga rigaValue = new PopolaRiga(riga,whoIs,null);
                valoriMdnMap.put(riga.Z_Prodotto__c,rigaValue);
            }
        }

        for(String idProduct : trattSquadre.keySet()){
            String whoIs = idWhoisMap.get(idProduct);
            for(Z_Righe_MDN__c riga : trattSquadre.get(idProduct)){
                if(mappaturaMacro.containsKey(idProduct)){
                    PopolaRiga rigaValue = new PopolaRiga(riga,whoIs,'Macrofamiglia');
                    valoriMdnMap.put(riga.Z_Prodotto__r.Z_MacroFamiglia__c,rigaValue);
                } else {
                    PopolaRiga rigaValue = new PopolaRiga(riga,whoIs,'Squadra');
                    valoriMdnMap.put(riga.Z_Prodotto__r.Z_MacroFamiglia__c,rigaValue);
                }
            }
        }

        for(String idProduct : trattAltre.keySet()){
            String whoOtherIs = prodottoRecordtype.get(idProduct);
            for(Z_Righe_MDN__c riga : trattAltre.get(idProduct)){
                PopolaRiga rigaValue = new PopolaRiga(riga,'other',whoOtherIs);
                valoriMdnMap.put(idProduct,rigaValue);
            }
        }

        mappaturaTrattativeExtra.putAll(trattMacrocat);
        mappaturaTrattativeExtra.putAll(trattSquadre);
        mappaturaTrattativeExtra.putAll(trattAltre);
    }

    public PageReference eroga2(){
        PageReference retPage;
        disableSave = false;

        if(disableSave){
            return null;
        } else {

            return eroga();
        }

    }

    public Z_Righe_MDN__c generaRigaMDN(String raggruppamentoId, PopolaRiga rigaWrapper, CustRiga crow, String prodId, String prodRT, Z_Righe_MDN__c settingRow, Boolean isSquadra){
        Z_Righe_MDN__c rigaMDN = new Z_Righe_MDN__c();
        rigaMDN.Z_Sottogruppo__c = null;
        rigaMDN.Z_Gruppo__c= null;
        rigaMDN.Z_Squadra__c= null;
        rigaMDN.Z_Macrofamiglia__c = null;

        rigaMDN.Z_RecordType_prodotto__c = prodRT!=null? prodRT : rigaWrapper.recordtypeProdotto;
        rigaMDN.Z_Prodotto__c = prodId!=null? prodId : rigaWrapper.idProdotto;
        rigaMDN.Z_RecCumStim__c = 0;
        rigaMDN.Z_Sconto_Base__c = 0;
        rigaMDN.RigaInExtrasconto__c = null;
        rigaMDN.Z_RecCumStim__c = crow.RecuperoStimato;

        if(settingRow != null) {
            rigaMDN.Z_Codice_prodotto__c = isSquadra? settingRow.Z_Prodotto__r.ProductCode : settingRow.Z_Prodotto__r.Z_Squadra__r.ProductCode;
            rigaMDN.Name = isSquadra? settingRow.Z_Prodotto__r.Name : settingRow.Z_Prodotto__r.Z_Squadra__r.Name;
            rigaMDN.ExtId4GeneraTrattative__c = todayDateS+settingRow.Z_Prodotto__r.Z_Macrofamiglia__c ;
            rigaMDN.Z_Sconto_Base__c = ProductMacroWrapperMap.get(settingRow.Z_Prodotto__r.Z_Macrofamiglia__c).extraSconto;
            rigaMDN.Z_Macrofamiglia__c   = settingRow.Z_Prodotto__r.Z_Macrofamiglia__c;

        } else {
            rigaMDN.Z_Codice_prodotto__c = rigaWrapper.codiceProdotto;
            rigaMDN.Name =  rigaWrapper.nomeTrattativa;
            rigaMDN.ExtId4GeneraTrattative__c = todayDateS+rigaWrapper.idProdotto;
            rigaMDN.Z_Sconto_Base__c =  ProductMacroWrapperMap.get(rigaMDN.Z_Prodotto__c).extraSconto;
        }

        rigaMDN.Z_Fatt_Target_Famiglia__c = ((rigaMDN.Z_RecCumStim__c/rigaMDN.Z_Sconto_Base__c)*100).setScale(2);

        mapProductExtKey.put(rigaMDN.Z_Prodotto__c,raggruppamentoId+rigaMDN.Z_Prodotto__c);

        system.debug('$$$mapExt ErogaExtrasconto - generaRigaMDN: rigaMDN.ExtId4GeneraTrattative__c > ' + rigaMDN.ExtId4GeneraTrattative__c);

        return rigaMDN;
    }

    public PageReference eroga(){
        PageReference retPage;
        //Verifica possibilità di erogazione trattativa
        String msgAbil = ControlloAbilitazioneProfili.checkProfile(currTrattId);
        Boolean blockCalcola = false;//BICSWITCHON 15/12/2020
        for(MacroWrapper mw: MacroWrapperList){//BICSWITCHON 15/12/2020
            if(mw.extraSconto==0){//BICSWITCHON 15/12/2020
                blockCalcola=true;
                break;
            }
        }
        if(blockCalcola){//BICSWITCHON 15/12/2020
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,Label.ErrorExtrscontoZero));//BICSWITCHON 15/12/2020
        }else {
            if (String.isBlank(msgAbil)) {
                Map<Id, Trattativa__c> mapSelTratt = new Map<Id, Trattativa__c>();
                Id selOppId;
                for (Trattativa trat : listTratt) {
                    if (trat.selected) {
                        mapSelTratt.put(trat.opp.Id, trat.opp);
                        selOppId = trat.opp.Id;
                    }
                }
                if (!mapSelTratt.isEmpty()) {
                    if (CheckModificaTratt(mapSelTratt)) {
                        calcolaFatturato();
                        if (!disableSave) {
                            Savepoint sp;
                            try {
                                Datetime todayDateTime = datetime.now();
                                String todayDateTimeS = todayDateTime + '';
                                String codiceCumulo = codClienteComplete + '_' + todayDateTimeS.trim().replace(':', '').replace(' ', '').replace('-', '');
                                todayDateS = todayDateTime + '_';
                                Date todayDate = System.today();
                                Date nextWeekDate = todayDate.addDays(7);

                                calcolaTrattative();

                                List<Trattativa__c> trattativeExtraList = new List<Trattativa__c>();
                                Map<String, List<Z_Righe_MDN__c>> matchRigheTrattativeExtra = new Map<String, List<Z_Righe_MDN__c>>();
                                Set<String> raggrupamentiIdSet = new Set<String>();
                                Set<String> extKeySet = new Set<String>();

                                Utility__c utCS = Utility__c.getinstance();
                                String tipoTrattativa = '04';
                                String modalitaRecupero = 'MR04';
                                String faseTrattativa = '05';
                                String famigliaArticolo = 'Famiglia';
                                String canaleTrattativa = 'Sell in';
                                String motivoSpesa = '10';
                                if (String.isNotBlank(utCS.SettingTrattativeExtrasconto__c)) {
                                    List<String> settingTrattativa = utCS.SettingTrattativeExtrasconto__c.split(';');
                                    //TipoTrattativa;ModalitàRecupero;Fase;FamigliaArticolo;Canale
                                    tipoTrattativa = settingTrattativa[0];
                                    modalitaRecupero = settingTrattativa[1];
                                    faseTrattativa = settingTrattativa[2];
                                    famigliaArticolo = settingTrattativa[3];
                                    canaleTrattativa = settingTrattativa[4];
                                    motivoSpesa = settingTrattativa[5];
                                }

                                Map<Id, List<String>> originalRowIdExtIdMap = new Map<Id, List<String>>();

                                for (String raggruppamentoId : mappaturaTrattativeExtra.keySet()) {
                                    system.debug('$$$ ErogaExtrasconto - eroga: raggruppamentoId > ' + raggruppamentoId);
                                    //String codiceCumulo = codClienteComplete+'_'+todayDateTimeS.trim().replace(':','').replace(' ','').replace('-','');
                                    //Creazione della trattativa
                                    //MARINELLI BICSWT-1480 - TRATTATIVE - Generazione Trattativa Nome trattativa supera lunghezza campo di 120 Caratteri
                                    String descrizioneString = nomeGG + ' - ' + prodottoMacrofamigliaNameMap.get(raggruppamentoId) + ' - ' + codiceCumulo;
                                    if(descrizioneString.length()>120){descrizioneString = descrizioneString.substring(0, 120);}


                                    Trattativa__c trattativaExtra = new Trattativa__c(
                                            Famiglia_Articolo__c = famigliaArticolo,
                                            Tipo_Trattativa__c = tipoTrattativa,
                                            Modalita_Recupero__c = modalitaRecupero,
                                            RecordTypeId = listRt[0].Id,
                                            Fase__c = faseTrattativa,
                                            Data_Approvazione__c = Date.Today(),
                                            Periodo_Dal__c = todayDate,
                                            Periodo_Al__c = nextWeekDate,
                                            Canale__c = canaleTrattativa,
                                            Valida_Sedi__c = true,
                                            Cliente__c = gg4ExtraId,
                                            Cliente__r = new Account(Z_IdCliente__c = codiceCliente, Id = gg4ExtraId),
                                            GG_Punto_Vendita__c = gg4ExtraId,
                                            GG_Punto_Vendita__r = new Account(Z_IdCliente__c = codiceCliente, Id = gg4ExtraId),
                                            Sede_Invio_MO_NC__c = sedeInvioExtrasconto,
                                            Area_Competenza__c = areaCompetenza,
                                            Motivo_Spesa__c = motivoSpesa,
                                            Erogazione_Terminata__c = true,
                                            Fatturato_Completato__c = true,//BICSWITCHON
                                            ExtId4GeneraTrattative__c = todayDateS + raggruppamentoId,
                                            CodiceCumulo__c = codiceCumulo,
                                            Descrizione__c = descrizioneString
                                            //Descrizione__c = nomeGG + ' - ' + prodottoMacrofamigliaNameMap.get(raggruppamentoId) + ' - ' + codiceCumulo
                                    );

                                    extKeySet.add(todayDateS + raggruppamentoId);
                                    trattativeExtraList.add(trattativaExtra);

                                    List<Z_Righe_MDN__c> righeMdnList = mappaturaTrattativeExtra.get(raggruppamentoId);
                                    for (Z_Righe_MDN__c riga : righeMdnList) {
                                        //riga.ExtId4GeneraTrattative__c = todayDateS+raggruppamentoId;
                                        List<String> listOfExtId = new List<String>();
                                        listOfExtId.add(todayDateS + raggruppamentoId + riga.Z_Prodotto__c);
                                        listOfExtId.add(todayDateS + raggruppamentoId + riga.Z_Prodotto__r.Z_Squadra__c);
                                        listOfExtId.add(todayDateS + raggruppamentoId + riga.Z_Prodotto__r.Z_Macrofamiglia__c);
                                        originalRowIdExtIdMap.put(riga.id, listOfExtId);

                                    }

                                    system.debug('$$$mapExt ErogaExtrasconto - eroga: originalRowIdExtIdMap > ' + originalRowIdExtIdMap);

                                    matchRigheTrattativeExtra.put(todayDateS + raggruppamentoId, righeMdnList);
                                    raggrupamentiIdSet.add(todayDateS + raggruppamentoId);
                                }

                                Map<String, Trattativa__c> keyIdMap = new Map<String, Trattativa__c>();
                                List<Z_Righe_MDN__c> righeToInsert = new List<Z_Righe_MDN__c>();

                                for (Trattativa__c tratt : [SELECT Id, ExtId4GeneraTrattative__c, Name, Descrizione__c, CodiceCumulo__c, Sede_Invio_MO_NC__c, Area_Competenza__c, Periodo_Dal__c, Periodo_Al__c FROM Trattativa__c WHERE ExtId4GeneraTrattative__c in :raggrupamentiIdSet]) {
                                    keyIdMap.put(tratt.ExtId4GeneraTrattative__c, tratt);
                                }

                                system.debug('$$$ ErogaExtrasconto - eroga: valoriMdnMap > ' + valoriMdnMap);
                                Map<Id, String> mappingExtraRow = new Map<Id, String>();
                                for (String raggruppamentoId : matchRigheTrattativeExtra.keySet()) {
                                    String[] arrTest = raggruppamentoId.split('_');
                                    String idProduct = arrTest[1];

                                    List<Z_Righe_MDN__c> righeMdnList = matchRigheTrattativeExtra.get(raggruppamentoId);
                                    CustRiga crow = new CustRiga();


                                    if (trattMacrocat.keySet().contains(idProduct)) {
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattMacrocat START');

                                        crow = new CustRiga();
                                        for (Z_Righe_MDN__c riga : righeMdnList) {
                                            popolaCalcoliRighe(riga, crow);
                                        }

                                        Z_Righe_MDN__c rigaMDN = generaRigaMDN(raggruppamentoId, valoriMdnMap.get(idProduct), crow, null, null, null, null);
                                        righeToInsert.add(rigaMDN);

                                        for (Z_Righe_MDN__c riga : righeMdnList) {
                                            mappingExtraRow.put(riga.Id, riga.ExtId4GeneraTrattative__c);
                                        }
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattMacrocat END');

                                    } else if (trattSquadre.keySet().contains(idProduct)) {
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattSquadre START');

                                        Map<Id, List<Z_Righe_MDN__c>> gruppiPerSquadreMap = new Map<Id, List<Z_Righe_MDN__c>>();
                                        List<Z_Righe_MDN__c> squadreRow = new List<Z_Righe_MDN__c>();

                                        for (Z_Righe_MDN__c riga : righeMdnList) {
                                            mappingExtraRow.put(riga.Id, riga.ExtId4GeneraTrattative__c);
                                            System.debug('$$$ ErogaExtrasconto - eroga : trattSquadre - riga.Z_Prodotto__r.Z_Squadra__c ' + riga.Z_Prodotto__r.Z_Squadra__c);
                                            if (riga.Z_Prodotto__r.Z_Squadra__c != null) {
                                                List<Z_Righe_MDN__c> rlist = new List<Z_Righe_MDN__c>();
                                                if (gruppiPerSquadreMap.keySet().contains(riga.Z_Prodotto__r.Z_Squadra__c)) {
                                                    rlist = gruppiPerSquadreMap.get(riga.Z_Prodotto__r.Z_Squadra__c);
                                                }
                                                rlist.add(riga);
                                                gruppiPerSquadreMap.put(riga.Z_Prodotto__r.Z_Squadra__c, rlist);
                                            } else {
                                                squadreRow.add(riga);
                                            }
                                        }


                                        List<Z_Righe_MDN__c> squadreRowFinal = new List<Z_Righe_MDN__c>();
                                        for (Z_Righe_MDN__c riga : squadreRow) {
                                            List<Z_Righe_MDN__c> rlist = new List<Z_Righe_MDN__c>();
                                            if (gruppiPerSquadreMap.get(riga.Z_Prodotto__c) != null) {
                                                rlist = gruppiPerSquadreMap.get(riga.Z_Prodotto__c);
                                                rlist.add(riga);
                                                gruppiPerSquadreMap.put(riga.Z_Prodotto__c, rlist);
                                            } else {
                                                squadreRowFinal.add(riga);
                                            }
                                        }

                                        Map<Id, List<Z_Righe_MDN__c>> verifySum = new Map<Id, List<Z_Righe_MDN__c>>();

                                        for (Z_Righe_MDN__c riga : squadreRowFinal) {
                                            List<Z_Righe_MDN__c> rowToVerifyList = new List<Z_Righe_MDN__c>();
                                            if (verifySum.keySet().contains(riga.Z_Prodotto__c)) {
                                                rowToVerifyList = verifySum.get(riga.Z_Prodotto__c);
                                            }
                                            rowToVerifyList.add(riga);
                                            verifySum.put(riga.Z_Prodotto__c, rowToVerifyList);
                                        }
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattSquadre - verifySum ' + verifySum);
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattSquadre - gruppiPerSquadreMap ' + gruppiPerSquadreMap);
                                        for (Id prodId : verifySum.keySet()) {
                                            List<Z_Righe_MDN__c> rowToVerifyList = verifySum.get(prodId);
                                            crow = new CustRiga();
                                            for (Z_Righe_MDN__c riga : rowToVerifyList) {
                                                popolaCalcoliRighe(riga, crow);
                                            }

                                            Z_Righe_MDN__c rigaMDN = generaRigaMDN(raggruppamentoId, valoriMdnMap.get(idProduct), crow, prodId, Cost.RECORD_TYPE_SQUADRA, rowToVerifyList[0], true);
                                            righeToInsert.add(rigaMDN);

                                        }

                                        for (Id squadra : gruppiPerSquadreMap.keySet()) {
                                            List<Z_Righe_MDN__c> gruppiRow = gruppiPerSquadreMap.get(squadra);
                                            crow = new CustRiga();
                                            for (Z_Righe_MDN__c riga : gruppiRow) {
                                                popolaCalcoliRighe(riga, crow);

                                            }

                                            Z_Righe_MDN__c rigaMDN = generaRigaMDN(raggruppamentoId, valoriMdnMap.get(idProduct), crow, gruppiRow[0].Z_Prodotto__r.Z_Squadra__c, Cost.RECORD_TYPE_SQUADRA, gruppiRow[0], false);
                                            righeToInsert.add(rigaMDN);

                                        }
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattSquadre END');
                                    } else if (trattAltre.keySet().contains(idProduct)) {
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattAltre START');
                                        Map<Id, List<Z_Righe_MDN__c>> gruppiPerSquadreMap = new Map<Id, List<Z_Righe_MDN__c>>();
                                        List<Z_Righe_MDN__c> squadreRow = new List<Z_Righe_MDN__c>();

                                        for (Z_Righe_MDN__c riga : righeMdnList) {
                                            mappingExtraRow.put(riga.Id, riga.ExtId4GeneraTrattative__c);

                                            if (riga.Z_Prodotto__r.Z_Squadra__c != null) {
                                                List<Z_Righe_MDN__c> rlist = new List<Z_Righe_MDN__c>();
                                                if (gruppiPerSquadreMap.keySet().contains(riga.Z_Prodotto__r.Z_Squadra__c)) {
                                                    rlist = gruppiPerSquadreMap.get(riga.Z_Prodotto__r.Z_Squadra__c);
                                                }
                                                rlist.add(riga);
                                                gruppiPerSquadreMap.put(riga.Z_Prodotto__r.Z_Squadra__c, rlist);
                                            } else {
                                                squadreRow.add(riga);
                                            }
                                        }

                                        Map<Id, List<Z_Righe_MDN__c>> verifySum = new Map<Id, List<Z_Righe_MDN__c>>();

                                        for (Z_Righe_MDN__c riga : squadreRow) {

                                            List<Z_Righe_MDN__c> rowToVerifyList = new List<Z_Righe_MDN__c>();

                                            if (verifySum.keySet().contains(riga.Z_Prodotto__c)) {
                                                rowToVerifyList = verifySum.get(riga.Z_Prodotto__c);
                                            }

                                            rowToVerifyList.add(riga);
                                            verifySum.put(riga.Z_Prodotto__c, rowToVerifyList);
                                        }

                                        for (Id prodId : verifySum.keySet()) {
                                            List<Z_Righe_MDN__c> rowToVerifyList = verifySum.get(prodId);
                                            crow = new CustRiga();
                                            for (Z_Righe_MDN__c riga : rowToVerifyList) {
                                                popolaCalcoliRighe(riga, crow);
                                            }


                                            Z_Righe_MDN__c rigaMDN = generaRigaMDN(raggruppamentoId, valoriMdnMap.get(idProduct), crow, prodId, Cost.RECORD_TYPE_SQUADRA, rowToVerifyList[0], true);
                                            righeToInsert.add(rigaMDN);

                                        }

                                        for (Id squadra : gruppiPerSquadreMap.keySet()) {
                                            List<Z_Righe_MDN__c> gruppiRow = gruppiPerSquadreMap.get(squadra);
                                            crow = new CustRiga();
                                            for (Z_Righe_MDN__c riga : gruppiRow) {
                                                popolaCalcoliRighe(riga, crow);

                                            }


                                            Z_Righe_MDN__c rigaMDN = generaRigaMDN(raggruppamentoId, valoriMdnMap.get(idProduct), crow, gruppiRow[0].Z_Prodotto__r.Z_Squadra__c, Cost.RECORD_TYPE_SQUADRA, gruppiRow[0], false);
                                            righeToInsert.add(rigaMDN);

                                        }
                                        System.debug('$$$ ErogaExtrasconto - eroga : trattAltre END');
                                    }

                                    //VariabiliStatiche.runErogaExtraTratt = true;
                                    //VariabiliStatiche.stopCalloutWsSconti = true;
                                    //WS_ScontiManager.retrieveScontiMDN(righeMdnList,trattativaExtra);
                                    //calcolaScontoFinaleNew(crow, righeMdnList);

                                }
                                sp = Database.setSavepoint();

                                insert trattativeExtraList;

                                trattativeErogate = [SELECT Id, ExtId4GeneraTrattative__c, Descrizione__c, CodiceCumulo__c, GG_Punto_Vendita__c, Name, Periodo_Al__c, Periodo_Dal__c, Area_Competenza__c, Sede_Invio_MO_NC__c,Canale__c/*BICSWT-991*/ FRom Trattativa__c WHERE ExtId4GeneraTrattative__c in :extKeySet];
                                for (Z_Righe_MDN__c riga : righeToInsert) {
                                    for (Trattativa__c trat : trattativeErogate) {


                                        if (riga.ExtId4GeneraTrattative__c == trat.ExtId4GeneraTrattative__c) {
                                            riga.Z_GG_Rif__c = trat.GG_Punto_Vendita__c;
                                            riga.Trattativa__c = trat.Id;
                                            break;
                                        }
                                    }
                                }

                                //Inserimento righe MDN
                                if (righeToInsert.size() > 0) {

                                    insert righeToInsert;

                                    //List<Z_Righe_MDN__c> righeInExtra = [SELECT Id, ExtId4GeneraTrattative__c FROM Z_Righe_MDN__c WHERE ExtId4GeneraTrattative__c in :mappingExtraRow.values()];
                                    List<Z_Righe_MDN__c> righeInExtra = [SELECT Z_Prodotto__c, Id, ExtId4GeneraTrattative__c FROM Z_Righe_MDN__c WHERE Id in :righeToInsert];

                                    for (Z_Righe_MDN__c rigaCumulata : righeListOriginal) {

                                        List<String> listOfExternal = originalRowIdExtIdMap.get(rigaCumulata.Id);
                                        System.debug('$$$ ErogaExtrasconto - eroga : listOfExternal ' + listOfExternal);
                                        for (Z_Righe_MDN__c rigaExtra : righeInExtra) {

                                            System.debug('$$$ ErogaExtrasconto - eroga : rigaExtra.ExtId4GeneraTrattative__c ' + rigaExtra.ExtId4GeneraTrattative__c);
                                            if (listOfExternal.contains(mapProductExtKey.get(rigaExtra.Z_Prodotto__c))) {
                                                rigaCumulata.RigaInExtrasconto__c = rigaExtra.Id;
                                                //rigaCumulata.ExtId4GeneraTrattative__c = rigaExtra.ExtId4GeneraTrattative__c;
                                            }
                                        }
                                    }

                                    VariabiliStatiche.runTriggerRigheMDN = false; //BICSWITCHON
                                    update righeListOriginal;

                                    List<Trattativa__c> tratListToUpdate = new List<Trattativa__c>();
                                    for (Trattativa trat : listTratt) {
                                        if (trat.selected) {
                                            trat.opp.CodiceCumulo__c = codiceCumulo;
                                            trat.opp.Erogazione_Terminata__c = true;
                                            tratListToUpdate.add(trat.opp);
                                        }
                                    }
                                    update tratListToUpdate;
                                }

                                savedOK = true;

                                retPage = retPage;
                            } catch (Exception e) {
                                if (sp != null) {
                                    Database.rollback(sp);
//                            oppExtra = oppExtra.clone(false,false);
                                }
                                System.debug('$$$ ErogaExtrasconto - eroga : Exception ' + e.getMessage() + ' ' + e.getStackTraceString());
                                SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
                            }
                        } else {
                            return null;
                        }
                    } else {
                        SystemMessage.messageWarning(Label.ErrorModifica);
                    }

                } else {
                    SystemMessage.messageWarning(Label.ErrorSelezione);
                }

            } else {
                SystemMessage.messageWarning(msgAbil);
            }
        }

        return retPage;
    }

    Boolean CheckModificaTratt(Map<Id,Trattativa__c> mapSelTratt){
        Boolean retVal=true;
        for(Trattativa__c opp: [SELECT Id,systemmodstamp FROM Trattativa__c WHERE Id IN :mapSelTratt.keySet() FOR update]){
            if(opp.systemmodstamp!=mapSelTratt.get(opp.Id).systemmodstamp){
                retVal= false;
                break;
            }
        }
        return retVal;
    }


    void popolaCalcoliRighe(Z_Righe_MDN__c riga, CustRiga cr){

        cr.FattTargetFam += (riga.Z_Fatt_Target_Famiglia__c!=null? riga.Z_Fatt_Target_Famiglia__c : 0);
        Decimal costoGG =  (riga.Z_Fatt_Target_RR__c*(1-riga.Z_Scost_Listini__c/100))*(1-riga.Z_Sconto_GG__c/100);
        cr.FattTarget += (costoGG!=null? costoGG : 0);
        //cr.FattTarget += (riga.Z_Costo_GGstimFam__c!=null? riga.Z_Costo_GGstimFam__c : 0);
        cr.ScontoBaseNum += (riga.Z_Fatt_Sconto__c!=null? riga.Z_Fatt_Sconto__c : 0);
        cr.ScontoBaseDen += (riga.Z_Fatt_Target_RR__c!=null? riga.Z_Fatt_Target_RR__c : 0);
        cr.RecuperoStimato += (riga.Z_Rec_Stim_out__c!=null? riga.Z_Rec_Stim_out__c : 0);

    }
    //Rappresenta la macrofamiglia aggregata
    class CustRiga{
        public decimal FattTargetFam{get; set;}
        public decimal FattTarget{get; set;}
        public decimal ScontoBaseNum{get; set;}
        public decimal ScontoBaseDen{get; set;}
        public decimal RecuperoStimato{get; set;}
        public CustRiga(){
            FattTargetFam   = 0;
            ScontoBaseNum   = 0;
            ScontoBaseDen   = 0;
            RecuperoStimato = 0;
            FattTarget      = 0;
        }
    }
    public class Trattativa{
        public boolean selected{get; set;}
        public Trattativa__c opp{get; set;}
        public Trattativa(Trattativa__c opp, Id currTrattId){
            selected = opp.Id == currTrattId? true : false;
            this.opp = opp;
        }
    }

    public class PopolaRiga{
        public String nomeTrattativa{get; set;}
        public String codiceProdotto{get; set;}
        public String idProdotto{get; set;}
        public String macrofamigliaId {get; set;}
        public String recordtypeProdotto {get; set;}

        public PopolaRiga(Z_Righe_MDN__c riga, Map<Id,Product2> prodMap){
            if(riga.Z_Prodotto__r.RecordType.Name=='Macrofamiglia'){
                nomeTrattativa = prodMap.get(riga.Z_Prodotto__c).Name;
            } else {
                nomeTrattativa = prodMap.get(riga.Z_Prodotto__r.Z_Macrofamiglia__c).Name;
            }
            idProdotto = riga.Z_Prodotto__c;
        }

        public PopolaRiga(Z_Righe_MDN__c riga, String whoIs, String whoOtherIs){
            System.debug('$$$ ErogaExtrasconto - PopolaRiga : riga.Z_Prodotto__r.Name ' +riga.Z_Prodotto__r.Name);
            System.debug('$$$ ErogaExtrasconto - PopolaRiga : riga.Z_Prodotto__r.Z_Squadra__r.Name ' +riga.Z_Prodotto__r.Z_Squadra__r.Name);
            System.debug('$$$ ErogaExtrasconto - PopolaRiga : riga.Z_Prodotto__r.Z_Macrofamiglia__r.Name ' +riga.Z_Prodotto__r.Z_Macrofamiglia__r.Name);

            if(whoIs=='Macrofamiglia'){
                nomeTrattativa = riga.Z_Prodotto__r.Name;
                codiceProdotto = riga.Z_Prodotto__r.ProductCode;
                recordtypeProdotto = Cost.RECORD_TYPE_MACROFAMIGLIA;
                idProdotto = riga.Z_Prodotto__c;
            } else if (whoIs=='Squadra'){
                if(whoOtherIs=='Macrofamiglia'){
                    nomeTrattativa = riga.Z_Prodotto__r.Z_Macrofamiglia__r.Name;
                    codiceProdotto = riga.Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode;
                    idProdotto = riga.Z_Prodotto__r.Z_Macrofamiglia__c;
                } else {
                    nomeTrattativa = riga.Z_Prodotto__r.Name;
                    codiceProdotto = riga.Z_Prodotto__r.ProductCode;
                    macrofamigliaId = riga.Z_Prodotto__r.Z_Macrofamiglia__c;
                    idProdotto = riga.Z_Prodotto__c;
                }
                recordtypeProdotto = Cost.RECORD_TYPE_SQUADRA;
            } else {

                if(whoOtherIs=='Macrofamiglia'){
                    nomeTrattativa = riga.Z_Prodotto__r.Z_Macrofamiglia__r.CodeAndName__c;
                    codiceProdotto = riga.Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode;
                    idProdotto = riga.Z_Prodotto__r.Z_Macrofamiglia__c;
                    recordtypeProdotto = Cost.RECORD_TYPE_SQUADRA;
                } else {
                    nomeTrattativa = riga.Z_Prodotto__r.Z_Squadra__r.CodeAndName__c;
                    codiceProdotto = riga.Z_Prodotto__r.Z_Squadra__r.ProductCode;
                    idProdotto = riga.Z_Prodotto__r.Z_Squadra__c;
                    recordtypeProdotto = Cost.RECORD_TYPE_SQUADRA;
                }
            }
        }
    }

    //BICSWITCHON
    public PageReference processCheckAllChange(){
        for(Trattativa ct : listTratt){
            ct.selected = checkAllValue;
        }
        disableSave = true;
        refreshMacro = true;
        return null;
    }

    //BICSWITCHON
    public PageReference processCheckChange(){
        system.debug('check');
        Boolean allChecked = true;
        for(Trattativa ct : listTratt){
            if(!ct.selected){
                allChecked = false;
                break;
            }
        }
        checkAllValue = allChecked;
        disableSave = true;
        refreshMacro = true;
        return null;
    }

    public class MacroWrapper {
        public Product2 prod {get; set;}
        public CustRiga crow {get; set;}
        public Decimal fatturatoTarget {get; set;}
        public Decimal recuperoStimato {get; set;}
        public Decimal extraSconto {get; set;}
        public Decimal extraScontoMassimo {get; set;}
        public String Name {get; set;}
        public Boolean errorRow {get; set;}
        public Id productId {get; set;}


        public MacroWrapper(Product2 prod, CustRiga crow) {
            Integer scaleScontoBase = Z_Righe_MDN__c.Z_Sconto_Base__c.getDescribe().getScale();
            Integer scaleFatturatoTarget = Z_Righe_MDN__c.Fatturato_Target__c.getDescribe().getScale();
            Integer scaleRecuperoStimato = Z_Righe_MDN__c.Recupero_Stimato__c.getDescribe().getScale();
            this.prod = prod;
            this.crow = crow;
            name = prod.Name;
            productId = prod.Id;
            fatturatoTarget = Util_Decimal.arrotondaValore(crow.FattTarget, scaleFatturatoTarget, true);
            recuperoStimato = Util_Decimal.arrotondaValore(crow.RecuperoStimato, scaleRecuperoStimato, true);
            Decimal scontoBase = crow.FattTarget<>0? (crow.RecuperoStimato/crow.FattTarget)*100 : 0;
            extraSconto = Util_Decimal.arrotondaValore(scontoBase, scaleScontoBase, true);
            Decimal maxExtrasconto = prod.ValoreMassimoExtrasconto__c!= null ? prod.ValoreMassimoExtrasconto__c : 0;
            extraScontoMassimo = extraSconto > maxExtrasconto ? extraSconto : maxExtrasconto;
            errorRow = false;

        }
    }

    public void calcolaTrattativeMacro(){
        prodottoMacrofamigliaNameMap = new Map<Id,String>();
        Set<Id> trattativeSelected = new Set<Id>();

        for(Trattativa trat: listTratt){
            if(trat.selected){
                trattativeSelected.add(trat.opp.Id);
            }
        }

        righeListOriginal = [SELECT Id, Name, Z_Fatt_Target_Famiglia__c, Z_RecCumStim__c, Z_Sconto_Base__c, Z_Sconto__c, Z_Fatt_Sconto__c , Z_Fatt_Target_RR__c, Z_Rec_Stim_out__c,Z_Prodotto__r.Z_MacroFamiglia__c, Z_Prodotto__r.Z_MacroFamiglia__r.CodeAndName__c, Z_Prodotto__r.Z_Squadra__r.CodeAndName__c, Z_Prodotto__r.Z_MacroFamiglia__r.ProductCode, Z_Prodotto__r.Z_Squadra__r.ProductCode, Z_Scost_Listini__c, Z_Fatt_target_articolo__c, Z_Prodotto__c, Z_Prodotto__r.RecordType.Name, Z_Prodotto__r.Name, Z_Prodotto__r.RecordTypeId, Z_Prodotto__r.Z_Squadra__c, Z_Prodotto__r.ProductCode, Trattativa__c, Z_Codice_prodotto__c, Z_RecordType_prodotto__c,Z_GG_Rif__c, Z_Prezzo_GG_st__c, Z_Qconfezione__c, Z_QtaMinAcq__c, Z_Costo__c, Z_Sottogruppo__c, Z_Gruppo__c, Z_Squadra__c, Z_Macrofamiglia__c, Z_Squadra__r.Name, Z_Macrofamiglia__r.Name,  Z_Squadra__r.ProductCode, Z_Macrofamiglia__r.ProductCode, Z_Prodotto__r.CodeAndName__c, Z_Macrofamiglia__r.CodeAndName__c, Z_Squadra__r.CodeAndName__c, ExtId4GeneraTrattative__c, RigainExtrasconto__c, Z_Sconto_GG__c, Z_Prodotto__r.Z_Macrofamiglia__r.Name, Z_Prodotto__r.Z_Squadra__r.Name FROM Z_Righe_MDN__c WHERE Trattativa__c in :trattativeSelected];

        trattPreviewMacrocat = new  Map<String,List<Z_Righe_MDN__c>>();
        Set<Id> productsIdSet = new Set<Id>();

        for (Z_Righe_MDN__c rigaMDN : righeListOriginal){
            List<Z_Righe_MDN__c> lista = new List<Z_Righe_MDN__c>();
            if(rigaMDN.Z_Prodotto__r.RecordType.Name == 'Macrofamiglia'){
                lista = new List<Z_Righe_MDN__c>();
                if(trattPreviewMacrocat.keySet().contains(rigaMDN.Z_Prodotto__c)){
                    lista = trattPreviewMacrocat.get(rigaMDN.Z_Prodotto__c);
                }
                lista.add(rigaMDN);
                trattPreviewMacrocat.put(rigaMDN.Z_Prodotto__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__c,rigaMDN.Z_Prodotto__r.Name);
                productsIdSet.add(rigaMDN.Z_Prodotto__c);

            } else {
                lista = new List<Z_Righe_MDN__c>();
                if(trattPreviewMacrocat.keySet().contains(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c)){
                    lista = trattPreviewMacrocat.get(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c);
                }
                lista.add(rigaMDN);
                trattPreviewMacrocat.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,lista);
                prodottoMacrofamigliaNameMap.put(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c,rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__r.Name);
                productsIdSet.add(rigaMDN.Z_Prodotto__r.Z_MacroFamiglia__c);
            }
        }

        prodMap = new Map<Id,Product2>([SELECT Id, Name, Z_Macrofamiglia__r.Name, ProductCode, Z_Macrofamiglia__r.ProductCode, ValoreMassimoExtrasconto__c from product2 WHERE id in :productsIdSet]);

        valoriMdnListMap = new Map<Id,List<PopolaRiga>>();
        for(String idProduct : trattPreviewMacrocat.keySet()){
            List<PopolaRiga> righeList = new List<PopolaRiga>();
            for(Z_Righe_MDN__c riga : trattPreviewMacrocat.get(idProduct)){
                PopolaRiga rigaValue = new PopolaRiga(riga,prodMap);
                righeList.add(rigaValue);
            }
            valoriMdnListMap.put(idProduct,righeList);
        }
    }

    public PageReference cancel(){
        String idRedirect = ApexPages.currentPage().getParameters().get('idCliente') != null ? ApexPages.currentPage().getParameters().get('idCliente') : ApexPages.currentPage().getParameters().get('id');
        PageReference page = new PageReference('/'+idRedirect);
        page.setRedirect(true);
        return page;
    }
}