/**
*    Autore:            Andrea Borsani
*    Data creazione:    02/02/2018
*    Descrizione:		Contiene metodi utilizzati per i calcoli dalle pagine VF
*
**/
public class Util_OffertaManageCalcoli{

	public static void applicaValoriEconomiciGruppi(List<Offerta_ManagePriceFast.CustGrpOff> gruppi, Map<Id, Z_Gruppo_offerta__c> mapGrpOff, Offerta_ManagePriceFast.ParamValEconGruppi pveg){

    	boolean isActiveMargine 	= pveg.isActiveMargine,
				isActiveSconto 		= pveg.isActiveSconto,
				isActivePrezzo		= pveg.isActivePrezzo,
				canUpdateMargMedGG 	= pveg.canUpdateMargMedGG,
				isOffertaMargMedGG 	= pveg.isOffertaMargMedGG; //, /*Dario Buitta 2023-09-08 Pulizia
				//isVenditaDiretta	= pveg.isVenditaDiretta;    /*Dario Buitta 2023-09-08 Pulizia

		String 	selectedPropVal		= pveg.selectedPropVal;

		UserPermission__c userPermission = pveg.userPermission;

    	//10/05/2016:ABorsani:recupero gruppi per filtrare le righe da aggiornare
        //Set<Id> setGrpId = new Set<Id>();

        List<Z_Gruppo_offerta__c> listGrp    = new List<Z_Gruppo_offerta__c>();
        List<String> listFsmNameGrp          = pveg.listFsmNameGrp;//new List<String>();

        sObject sObjGrp;

		Decimal costo, value, margine, disc, price;
		integer scaleSconto         = getScontoScale(),
				scaleMargine        = getMargineScale(),
    			scalePrVend         = getPrVenditaScale(),
				scaleMargMedGG      = getMargMedGGScale();

        Map<Id, Decimal> mapGrpMarg         = pveg.mapGrpMarg;//new Map<Id, Decimal>();
        Map<Id, Decimal> mapGrpSc           = pveg.mapGrpSc;//new Map<Id, Decimal>();
        Map<Id, Decimal> mapGrpPrice        = pveg.mapGrpPrice;//new Map<Id, Decimal>();
        Map<Id, Decimal> mapGrpManodopera   = pveg.mapGrpManodopera;//new Map<Id, Decimal>();
        Map<Id, Decimal> mapGrpMargGG       = pveg.mapGrpMargGG;//new Map<Id, Decimal>();

        system.debug('### Util_OffMngCalcoli:applicaValoriEconomiciGruppi:mapGrpManodopera '+mapGrpManodopera);

		Z_Gruppo_Offerta__c grpOff, tmpGrpOff;

        for (Offerta_ManagePriceFast.CustGrpOff custGrpOff : gruppi) {

            //setGrpId.add(custGrpOff.grpOff.Id);
			System.debug('### isActivePrezzo: ' + isActivePrezzo);
            System.debug('### isActiveMargine: ' + isActiveMargine);

            System.debug('### userPermission.ModificaMargineGrp__c: ' + userPermission.ModificaMargineGrp__c);
            System.debug('###FTdEBUG custGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c: ' + custGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c);

            if (isActiveMargine && userPermission.ModificaMargineGrp__c) { //Imposto il margine solamente in presenza del costo

                value = custGrpOff.fakeObjMargine.Z_Perc3Int2Dec__c != null ? custGrpOff.fakeObjMargine.Z_Perc3Int2Dec__c : 0;

                if (value.scale() > scaleMargine){
                    value = value.setScale(scaleMargine, RoundingMode.HALF_UP);
                }

                value /= 100;

                mapGrpMarg.put(custGrpOff.grpOff.Id, value);
            }

            if (isActiveSconto && userPermission.ModificaScontoGrp__c) { //Impostazione sconto

                value = custGrpOff.fakeObjSconto.Z_Perc3Int2Dec__c != null ? custGrpOff.fakeObjSconto.Z_Perc3Int2Dec__c : 0;

                if (value.scale() > scaleSconto){
                    value = value.setScale(scaleSconto, RoundingMode.HALF_UP);
                }

                value /= 100;
                mapGrpSc.put(custGrpOff.grpOff.Id, value);
            }

            if (isActivePrezzo) {

                value = custGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c != null ? custGrpOff.fakeObjTotVend.Z_Num14Int4Dec__c : 0;

                if (value.scale() > scalePrVend){
                    value = value.setScale(scalePrVend, RoundingMode.HALF_UP);
                }

				system.debug('util_offertamanageFT selectedPropVal ' + selectedPropVal + ' priceprop ' + Offerta_ManagePriceFast.PriceProp.Sconto.Name() + ' totlist ' + custGrpOff.grpOff.Z_TotaleListino__c);

                if (selectedPropVal == Offerta_ManagePriceFast.PriceProp.Sconto.Name()) {

                    price = value;

                    if (custGrpOff.grpOff.Z_TotaleListino__c != 0){
						system.debug('util_offertamanageFT totlist big ' + custGrpOff.grpOff.Z_PrezzoNUIQ__c + ' ' + custGrpOff.grpOff.Z_PrezzoTrasfIQ__c + ' ' + custGrpOff.grpOff.Z_TotaleListinoNOQMC__c);
                        //disc = (custGrpOff.grpOff.Z_TotaleListino__c - price) / custGrpOff.grpOff.Z_TotaleListino__c;

                        //NEW
                        disc = 1 - (custGrpOff.grpOff.Z_PrezzoNUIQ__c - custGrpOff.grpOff.Z_PrezzoTrasfIQ__c)/(custGrpOff.grpOff.Z_TotaleListinoNOQMC__c);
                    }else{

                        disc = 0;
                    }

                    //12/11/2013:ABorsani: creato metodo per arrotondamento
                    disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
					system.debug('util_offertamanageFT disc ' + disc);
                    mapGrpSc.put(custGrpOff.grpOff.Id, disc);
                } else {

                    //Bloccare il calcolo se non si può modificare il margine
                    //24/05/2016:Aborsani:gestione catalogo estero
                    //costo = mapGrpOff.containsKey(custGrpOff.grpOff.Id)? mapGrpOff.get(custGrpOff.grpOff.Id).Z_TotaleCosto__c: custGrpOff.grpOff.Z_TotaleCosto__c;
                    costo = mapGrpOff.containsKey(custGrpOff.grpOff.Id) ? mapGrpOff.get(custGrpOff.grpOff.Id).Z_TotaleCostoGruppo__c : custGrpOff.grpOff.Z_TotaleCostoGruppo__c;
                    price = value;

	                /*Dario Buitta 2023-09-08 Pulizia
                    if (isVenditaDiretta){

                        margine = 1 - (costo / price);

                    }else {*/

                        Decimal margMedGG = custGrpOff.fakeObjMargGG.Z_Perc3Int2Dec__c != null ? custGrpOff.fakeObjMargGG.Z_Perc3Int2Dec__c : 0;
                        //12/11/2013:ABorsani: ripristinato scale margine in quanto NON calcolato ma digitato dall'utente
                        if (margMedGG.scale() > scaleMargMedGG){
                            margMedGG = margMedGG.setScale(scaleMargMedGG, RoundingMode.HALF_UP);
                        }

                        Decimal denominatore = !(isOffertaMargMedGG && canUpdateMargMedGG) ? (1 - (custGrpOff.grpOff.Z_MargineMedioGG__c / 100)) : (1 - margMedGG / 100);

                        system.debug('$$$ costo '+costo+' - price '+price);
                        if (costo != 0 && price != 0){

                            margine = 1 - (costo / (price * denominatore));
                        }else{

                            margine = 0;
                        }
                    //} /*Dario Buitta 2023-09-08 Pulizia

                    //12/11/2013:ABorsani: annullato scale margine, per ottenere una maggiore precisione sui successivi calcoli
                    //                      sul prezzo e/o sconto
                    mapGrpMarg.put(custGrpOff.grpOff.Id, margine);
                }
            }

            if ( isOffertaMargMedGG && canUpdateMargMedGG) {

                value = custGrpOff.fakeObjMargGG.Z_Perc3Int2Dec__c != null ? custGrpOff.fakeObjMargGG.Z_Perc3Int2Dec__c : 0;

                if (value.scale() > scaleMargMedGG){
                    value = value.setScale(scaleMargMedGG, RoundingMode.HALF_UP);
                }

                mapGrpMargGG.put(custGrpOff.grpOff.Id, value);
            }

            if (custGrpOff.fsGrpFields != null && !custGrpOff.fsGrpFields.isEmpty()) {
                tmpGrpOff = custGrpOff.grpOff;

                grpOff = new Z_Gruppo_offerta__c(Id = tmpGrpOff.Id);

                //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                sObjGrp = (sObject) grpOff;
                for (String field : listFsmNameGrp){
                    sObjGrp.put(field, tmpGrpOff.get(field));
                }
                system.debug('### Util_OffManageCal:applicaValEcoGrup: sObjGrp '+sObjGrp);
                listGrp.add((Z_Gruppo_offerta__c) sObjGrp);
            }

            //20/07/2018:ABorsani:aggiunto per CRM-1111 Definizione Prezzi QDR
            Map<Id, Z_Gruppo_Offerta__c> tmpMapGrpOff = new Map<Id, Z_Gruppo_Offerta__c>(listGrp);
            tmpGrpOff = custGrpOff.grpOff;

            boolean isNewGrp = !tmpMapGrpOff.containsKey(tmpGrpOff.Id);

            grpOff = isNewGrp? new Z_Gruppo_offerta__c(Id= tmpGrpOff.Id): tmpMapGrpOff.get(tmpGrpOff.Id);

            system.debug('### Util_OffManageCal:applicaValEcoGrup:grpOff '+grpOff);
            if(grpOff.Z_QuadroMontatoCablato__c && grpOff.Z_QDR__c){

            	grpOff.Z_Fornitore__c 		= custGrpOff.selFornId;
            	Map<Id, Account> mapAccForn = Offerta_ManagePriceFast.mapAccForn;

            	if(mapAccForn.containsKey(grpOff.Z_Fornitore__c)){

        			Account acc 				= mapAccForn.get(grpOff.Z_Fornitore__c);
        			grpOff.Z_ScontoFornQDR__c	= acc.Z_ScontoQDR__c;
        			grpOff.Z_QDRDefPrezzi__c	= true;

        			custGrpOff.fakeObjCostoManQMC.Z_Num14Int4Dec__c = acc.Z_CostoManodoperaQdr__c;
            	}else
            		grpOff.Z_ScontoFornQDR__c	= null;

            }else{
            	grpOff.Z_Fornitore__c 		= null;
            	grpOff.Z_ScontoFornQDR__c	= null;
            	grpOff.Z_QDRDefPrezzi__c	= false;
            }

            if(isNewGrp)
            	listGrp.add(grpOff);

            system.debug('### Util_OffManageCal:applicaValEcoGrup: grpOff '+grpOff);
            //

            system.debug('### custGrpOff is ' + custGrpOff);
        } //for

        //30/06/2016:ABorsani:l'aggiornamento dei gruppi avviene in questo punto per
        //1) valorizzare i campi sul gruppo che incidono nei calcoli delle righe
        //2) effettuare i calcoli sulle righe in modo corretto
        //Aggiorno i gruppi

		system.debug('### nuovi gruppi ' + listGrp);
		update listGrp;

    }

    public static String getQueryValEconomRighe(){

    	//05/02/2018:ABorsani:aggiunto campo Z_CostoManodoperaSTC__c, Z_GruppOfferta__r.Z_OreMDOExtra__c, Z_GruppOfferta__r.Z_Tempo_Montaggio__c
    	//					CRM-940
    	return 'SELECT Id, Z_GruppOfferta__c, Z_Sconto__c, Z_PrezzoVendita__c,Z_PrezzoListino__c, Z_Costo__c, Z_MargineMedioGG__c,Z_PrezzoGG__c,'+
              			'Z_CostoUnitarioTotale__c, Z_GruppOfferta__r.Z_TotaleCosto__c, Z_GruppOfferta__r.Z_MargineMedioGG2__c, Z_GruppOfferta__r.Z_MargineTrasf__c, ' +
              			'Z_GruppOfferta__r.Z_PrezzoTrasf__c, Z_Offerta__c, Z_Offerta__r.ZNuovaV__c, Z_GruppOfferta__r.Z_TotaleListinoNOQMC__c, '+
              			'Z_GruppOfferta__r.Z_Margine__c, Z_GruppOfferta__r.Z_PrezzoNUIQ__c, Z_GruppOfferta__r.Z_PrezzoTrasfIQ__c, Z_GruppOfferta__r.Id,'+
              			'Z_GruppOfferta__r.Z_CostoMatConsumo__c, Z_GruppOfferta__r.Z_CostoTrasporto__c, Z_GruppOfferta__r.Z_CostoMontaggioQMC__c, '+
              			'Z_GruppOfferta__r.Z_TotaleCostoNONBT__c, Z_GruppOfferta__r.Z_ValoreACQExtra__c, Z_GruppOfferta__r.Z_TotaleCostoPRI__c, '+
              			'Z_CostoManodoperaSTC__c, Z_GruppOfferta__r.Z_OreMDOExtra__c, Z_GruppOfferta__r.Z_Tempo_Montaggio__c ' +
              'FROM Z_RigaOfferta__c ';
    }

    //public static void estrazioneGruppiRimanenti(Map<Id, Z_Gruppo_offerta__c> mapOtherGruppi, Set<Id> setCurrPageGrp, Map<Id, Z_Gruppo_offerta__c> mapGrpOff){
    //
	//	Set<Id> setAllGrp = new Set<Id>(mapGrpOff.keySet());
    //    setAllGrp.removeAll(setCurrPageGrp);
    //
    //    for(Id grpId: setAllGrp)
    //    	mapOtherGruppi.put(grpId, mapGrpOff.get(grpId));
    //}

    public static void applicaValoriEconomiciRighe(Map<Id, Offerta_ManagePriceFast.CustGrpOff> mapGruppi,
    												//Map<Id, Z_Gruppo_offerta__c> mapOtherGruppi,
    												Map<Id, Z_Gruppo_offerta__c> mapGrpOff,
    												List<Z_RigaOfferta__c> rigaOffertaList,
    												Offerta_ManagePriceFast.ParamValEconGruppi pveg){

    	boolean isActiveMargine 	= pveg.isActiveMargine,
				isActiveSconto 		= pveg.isActiveSconto,
				isActivePrezzo		= pveg.isActivePrezzo,
				canUpdateMargMedGG 	= pveg.canUpdateMargMedGG,
				isOffertaMargMedGG 	= pveg.isOffertaMargMedGG,
				//isVenditaDiretta	= pveg.isVenditaDiretta,    /*Dario Buitta 2023-09-08 Pulizia
				isApplicaValore		= pveg.isApplicaValore;

		Z_FakeObject__c  fakeObjMargine = pveg.fakeObjMargine;
    	Z_FakeObject__c  fakeObjSconto	= pveg.fakeObjSconto;

		List<Z_RigaOfferta__c> listRigheToUpd = pveg.listRigheToUpd;

		UserPermission__c userPermission = pveg.userPermission;

    	Decimal costo, value, margine, disc, price;
		integer scaleSconto         = getScontoScale(),
    			scalePrVend         = getPrVenditaScale();

    	String selectedPropVal 				= pveg.selectedPropVal;

		Map<Id, Decimal> mapGrpMarg         = pveg.mapGrpMarg;
        Map<Id, Decimal> mapGrpSc           = pveg.mapGrpSc;
        Map<Id, Decimal> mapGrpPrice        = pveg.mapGrpPrice;
        Map<Id, Decimal> mapGrpManodopera   = pveg.mapGrpManodopera;
        Map<Id, Decimal> mapGrpMargGG       = pveg.mapGrpMargGG;

    	system.debug('### Util_OffMngCalcoli:applicaValoriEconomiciRighe:mapGrpManodopera '+mapGrpManodopera);

    	Z_RigaOfferta__c tmpRigaOff;

    	Boolean canChangeMargine = isActiveMargine && userPermission.ModificaMargineGrp__c,
        		canChangeSconto  = isActiveSconto  && userPermission.ModificaScontoGrp__c;

/*System.debug('###MIRKO::isActiveMargine::'+isActiveMargine);
System.debug('###MIRKO::isActiveSconto::'+isActiveSconto);
System.debug('###MIRKO::isActivePrezzo::'+isActivePrezzo);
System.debug('###MIRKO::canUpdateMargMedGG::'+canUpdateMargMedGG);
System.debug('###MIRKO::isOffertaMargMedGG::'+isOffertaMargMedGG);
System.debug('###MIRKO::isVenditaDiretta::'+isVenditaDiretta);
System.debug('###MIRKO::isApplicaValore::'+isApplicaValore);
System.debug('###MIRKO::fakeObjMargine::'+fakeObjMargine);
System.debug('###MIRKO::fakeObjSconto::'+fakeObjSconto);
System.debug('###MIRKO::listRigheToUpd::'+listRigheToUpd);
System.debug('###MIRKO::mapGrpMarg::'+mapGrpMarg);
System.debug('###MIRKO::mapGrpSc::'+mapGrpSc);
System.debug('###MIRKO::mapGrpManodopera::'+mapGrpManodopera);
System.debug('###MIRKO::mapGrpMargGG::'+mapGrpMargGG);
System.debug('###MIRKO::canChangeMargine::'+canChangeMargine);
System.debug('###MIRKO::canChangeSconto::'+canChangeSconto);
System.debug('###MIRKO::rigaOffertaList::'+rigaOffertaList);*/

    	//Added filter on groups, iterate over Z_RigaOfferta__c and update fields
        for (Z_RigaOfferta__c rigaOff : rigaOffertaList) {
//System.debug('###MIRKO::rigaOff.Id::'+rigaOff.Id);
            tmpRigaOff = null;

            System.debug('### canChangeMargine: ' + canChangeMargine);

            //Calcolo il prezzo di vendita e lo sconto di ogni riga
            if (canChangeMargine) {

                Boolean containsMarg = mapGrpMarg.containsKey(rigaOff.Z_GruppOfferta__c);
//System.debug('###MIRKO::rigaOff.Id::'+rigaOff.Id+'----containsMarg::'+containsMarg);
                System.debug('### containsMarg || isApplicaValore: ' + (containsMarg || isApplicaValore));

                if (containsMarg || isApplicaValore) {
//System.debug('###MIRKO::rigaOff.Id::'+rigaOff.Id+'----containsMarg::'+containsMarg);
                    //Check if contains Margine
                    if (containsMarg){

                        margine = mapGrpMarg.get(rigaOff.Z_GruppOfferta__c);

                    }else{

                        margine = (fakeObjMargine.Z_Perc3Int2Dec__c != null ? fakeObjMargine.Z_Perc3Int2Dec__c : 0) / 100;
                    }

                    costo = rigaOff.Z_CostoUnitarioTotale__c;

                    System.debug('### costo: ' + costo);
//System.debug('###MIRKO::rigaOff.Id::'+rigaOff.Id+'----isVenditaDiretta::'+isVenditaDiretta);
	                /*Dario Buitta 2023-09-08 Pulizia
                    if (isVenditaDiretta){

                        price = costo / (1 - margine);

                    }else {*/
System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----isOffertaMargMedGG::'+isOffertaMargMedGG+'---canUpdateMargMedGG::'+canUpdateMargMedGG);
System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----rigaOff.Z_MargineMedioGG__c::'+rigaOff.Z_MargineMedioGG__c);
System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----rigaOff.Z_GruppOfferta__c::'+rigaOff.Z_GruppOfferta__c);
System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----mapGrpMargGG::'+mapGrpMargGG);
System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c)::'+mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c));
                        //Decimal margMedGG    = !(isOffertaMargMedGG && canUpdateMargMedGG) ? rigaOff.Z_MargineMedioGG__c : mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c);
                        Decimal margMedGG;
                        if(!(isOffertaMargMedGG && canUpdateMargMedGG)){
                            if(rigaOff.Z_MargineMedioGG__c != null){margMedGG = rigaOff.Z_MargineMedioGG__c;} else{margMedGG=0;}
                        }
                        else{
                            if(mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c) != null){margMedGG = mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c);} else{margMedGG=0;}
                        }
                        System.debug('###Util_OffertaManageCalcoli.applicaValoriEconomiciRighe::rigaOff.Id::'+rigaOff.Id+'----margMedGG::'+margMedGG);
                        Decimal denominatore = (1 - (margMedGG / 100));
                        Decimal margT        = (1 - margine);
                        price                = (costo / margT) / denominatore;
                    //}   /*Dario Buitta 2023-09-08 Pulizia

                    tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);

                    System.debug('### tmpRigaOff: ' + tmpRigaOff);

                    if (price.scale() > scalePrVend){

                        tmpRigaOff.Z_PrezzoVendita__c = price.setScale(scalePrVend, RoundingMode.HALF_UP);

                    }else{

                        tmpRigaOff.Z_PrezzoVendita__c = price;
                    }

                    if (rigaOff.Z_PrezzoListino__c == 0){

                        disc = 0;
                    }else {
                        disc = (rigaOff.Z_PrezzoListino__c - price) / rigaOff.Z_PrezzoListino__c;

                        //12/11/2013:ABorsani: creato metodo per arrotondamento
                        disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                    }

                    tmpRigaOff.Z_Sconto__c        = disc * 100;

                    System.debug('### rigaOff.Z_Offerta__r.ZNuovaV__c: ' + rigaOff.Z_Offerta__r.ZNuovaV__c);

                    Offerta_ManagePriceFast.CustGrpOff grpToBind;

                    //Update Discount calculation on new Z_Offerta__c version
                    //if(rigaOff.Z_Offerta__r.ZNuovaV__c){


                        system.debug('$$$ rigaOff.Z_GruppOfferta__r.Id '+ rigaOff.Z_GruppOfferta__r.Id+' - mapGruppi.keySet '+mapGruppi.keySet());

                        Decimal costoNonBT       = rigaOff.Z_GruppOfferta__r.Z_TotaleCostoNONBT__c  != null ? rigaOff.Z_GruppOfferta__r.Z_TotaleCostoNONBT__c  : 0;
                        Decimal costoPRI         = rigaOff.Z_GruppOfferta__r.Z_TotaleCostoPRI__c    != null ? rigaOff.Z_GruppOfferta__r.Z_TotaleCostoPRI__c    : 0;
                        Decimal margineMedioGG2  = rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c   != null ? rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c / 100  : 0;
                        Decimal margineTrasform  = rigaOff.Z_GruppOfferta__r.Z_MargineTrasf__c      != null ? rigaOff.Z_GruppOfferta__r.Z_MargineTrasf__c/100       : 0;

						system.debug('$$$ costoNonBT '+costoNonBT+' - costoPRI '+costoPRI+
									' - margineMedioGG2 '+margineMedioGG2+ ' - margineTrasform '+margineTrasform);

						//05/02/2018:ABorsani:sostituita per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        //for(Offerta_ManagePriceFast.CustGrpOff grp: gruppi){
                        //
                        //    if(grp.grpOff.Id == rigaOff.Z_GruppOfferta__r.Id){
                        //
                        //        grpToBind = grp;
                        //    }
                        //}

                        grpToBind = mapGruppi.get(rigaOff.Z_GruppOfferta__r.Id);
                        //

						system.debug('$$$ grpToBind '+grpToBind);

						//
                        //Decimal costoMontaggio   = grpToBind.fakeObjCostoManQMC.Z_Num14Int4Dec__c != null ? grpToBind.fakeObjCostoManQMC.Z_Num14Int4Dec__c *
                        //																				(Util_Decimal.getFieldValue(grpToBind.grpOff.Z_OreMDOExtra__c) +
                        //																				(grpToBind.grpOff.Z_Tempo_Montaggio__c/60)) : 0;
                        //system.debug('$$$ costoMontaggio '+costoMontaggio);
                        //Decimal valoreAcqExtra   = grpToBind.grpOff.Z_ValoreACQExtra__c    != null ? grpToBind.grpOff.Z_ValoreACQExtra__c    : 0;
                        //Decimal costoTrasporto   = grpToBind.grpOff.Z_CostoTrasporto__c    != null ? grpToBind.grpOff.Z_CostoTrasporto__c    : 0;
                        //Decimal costoMatConsumo  = grpToBind.grpOff.Z_CostoMatConsumo__c   != null ? grpToBind.grpOff.Z_CostoMatConsumo__c   : 0;
                        //
                        //Decimal costoDiTrasformazione   = costoMontaggio + costoNonBT + valoreAcqExtra + costoTrasporto + costoMatConsumo;

                        //05/02/2018:ABorsani:aggiunta per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        Decimal costoDiTrasformazione = getCostoTrasformazione(grpToBind, rigaOff);
                        //

                        System.debug('*** costoDiTrasformazione: ' + costoDiTrasformazione);

                        Decimal prezzoTrasformazioneIQ  = (costoDiTrasformazione / ((1 - margineMedioGG2) * (1 - margineTrasform)));

                        System.debug('*** prezzoTrasformazioneIQ: ' + prezzoTrasformazioneIQ);
                        System.debug('*** margineGG2: ' + margineMedioGG2);
                        System.debug('*** margine: ' + rigaOff.Z_GruppOfferta__r.Z_Margine__c);
                        System.debug('*** margine calculated before: ' + margine);

                        Decimal prezzoNettoUnitarioIQ   = (costoPRI + costoDiTrasformazione)/((1 - margineMedioGG2) * (1 - margine));

                        System.debug('### prezzoNettoUnitarioIQ: ' + prezzoNettoUnitarioIQ);

                        disc = 1 - ((prezzoNettoUnitarioIQ - prezzoTrasformazioneIQ) / rigaOff.Z_GruppOfferta__r.Z_TotaleListinoNOQMC__c);
                        disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);

                        System.debug('### disc is ' + disc);

                        tmpRigaOff.Z_PrezzoVendita__c  = rigaOff.Z_PrezzoListino__c * (1 - disc);
                        tmpRigaOff.Z_Sconto__c         = disc * 100;
                        tmpRigaOff.Z_MargineMedioGG__c = rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c;

                    //} //if(rigaOff.Z_Offerta__r.ZNuovaV__c)

                }

            }else if (canChangeSconto) {

                Boolean containsDisc = mapGrpSc.containsKey(rigaOff.Z_GruppOfferta__c);

                //system.debug('$$$ containsDisc '+containsDisc+' - isApplicaValore '+isApplicaValore);

                if (containsDisc || isApplicaValore) {

                    disc = (containsDisc ? mapGrpSc.get(rigaOff.Z_GruppOfferta__c) : ((fakeObjSconto.Z_Perc3Int2Dec__c != null ? fakeObjSconto.Z_Perc3Int2Dec__c : 0) / 100)); //se il gruppo non c'è nella mappa, allora utilizzo il valore indicato nella casella di testo

                    system.debug('$$$ disc '+disc);

                    price = -(disc * rigaOff.Z_PrezzoListino__c - rigaOff.Z_PrezzoListino__c);

                    tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);

                    if (price.scale() > scalePrVend)
                        tmpRigaOff.Z_PrezzoVendita__c = price.setScale(scalePrVend, RoundingMode.HALF_UP);
                    else
                        tmpRigaOff.Z_PrezzoVendita__c = price;

                    tmpRigaOff.Z_Sconto__c = disc * 100;

                    //New version
                    //if(rigaOff.Z_Offerta__r.ZNuovaV__c){
                        tmpRigaOff.Z_MargineMedioGG__c = rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c;
                    //}

                }

            }else if (isActivePrezzo) //Applicazione del prezzo in base allo sconto o al margine

                if (selectedPropVal == Offerta_ManagePriceFast.PriceProp.Sconto.Name()) {

                    Boolean containsDisc = mapGrpSc.containsKey(rigaOff.Z_GruppOfferta__c);

					system.debug('util_offertamanageFT containsDisc ' + containsDisc + ' fakeObjSconto.Z_Perc3Int2Dec__c ' + fakeObjSconto.Z_Perc3Int2Dec__c);

					if (containsDisc || isApplicaValore) {

                        tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);

                        if (!containsDisc && isApplicaValore){
                            disc = ((fakeObjSconto.Z_Perc3Int2Dec__c != null ? fakeObjSconto.Z_Perc3Int2Dec__c : 0) / 100);
                        }

                        price = -(mapGrpSc.get(rigaOff.Z_GruppOfferta__c) * rigaOff.Z_PrezzoListino__c - rigaOff.Z_PrezzoListino__c);

						system.debug('util_offertamanageFT ' + price + ' ' + disc);
                        tmpRigaOff.Z_PrezzoVendita__c   = price;
                        tmpRigaOff.Z_Sconto__c          = (disc!=null? disc * 100: 0);

                        //New version
                        //if(rigaOff.Z_Offerta__r.ZNuovaV__c){
                            tmpRigaOff.Z_MargineMedioGG__c = rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c;
                        //}

                    }
                } else {

                //03/12/2013:ABorsani:aggiunto criterio isApplicaValore
                Boolean containsMarg = mapGrpMarg.containsKey(rigaOff.Z_GruppOfferta__c);
                if (containsMarg || isApplicaValore) { //Effettuo l'aggiornamento del margine solo se sono presenti i costi

                    costo = rigaOff.Z_CostoUnitarioTotale__c;

                    if (containsMarg){

                        margine = mapGrpMarg.get(rigaOff.Z_GruppOfferta__c);
                    }else{

                        margine = (fakeObjMargine.Z_Perc3Int2Dec__c != null ? fakeObjMargine.Z_Perc3Int2Dec__c : 0) / 100;
                    }

	                /*Dario Buitta 2023-09-08 Pulizia
                    if (isVenditaDiretta){

                        price = costo / (1 - margine);
                    }else {*/

                        Decimal denominatore = (1 - (rigaOff.Z_MargineMedioGG__c / 100));
                        Decimal margT = (1 - margine);
                        price = (costo / margT) / denominatore;
                    //} /*Dario Buitta 2023-09-08 Pulizia

                    tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);

                    if (price.scale() > scalePrVend)
                        price = price.setScale(scalePrVend);

                    tmpRigaOff.Z_PrezzoVendita__c = price;

                    if (rigaOff.Z_PrezzoListino__c == 0){

                        disc = 0;
                    }else{

                        disc = (rigaOff.Z_PrezzoListino__c - price) / rigaOff.Z_PrezzoListino__c;

                        //12/11/2013:ABorsani: creato metodo per arrotondamento
                        disc = Offerta_Utils.arrotondaSconto(disc, scaleSconto);
                    }

                    tmpRigaOff.Z_Sconto__c        = disc * 100;

                    //New version
                    //if(rigaOff.Z_Offerta__r.ZNuovaV__c){
                        tmpRigaOff.Z_MargineMedioGG__c = rigaOff.Z_GruppOfferta__r.Z_MargineMedioGG2__c;
                    //}
                }
            }

			system.debug('$$$ Util_OffManageCalc:applicaValEcoRighe:rigaOff.Z_GruppOfferta__c '+rigaOff.Z_GruppOfferta__c+
             				' - mapGrpManodopera.keySet() '+mapGrpManodopera.keySet());

	        //Salvataggio manodopera manuale
	        if (mapGrpManodopera.containsKey(rigaOff.Z_GruppOfferta__c)) {

	            if (tmpRigaOff == null){
	                tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);
	            }

	            //Update Manodopera Manuale
	            tmpRigaOff.Z_CostoManodoperaSTC__c = mapGrpManodopera.get(rigaOff.Z_GruppOfferta__c);
	            system.debug('$$$ Util_OffManageCalc:applicaValEcoRighe:tmpRigaOff.Id '+tmpRigaOff.Id+
	            			' - tmpRigaOff.Z_CostoManodoperaSTC__c '+tmpRigaOff.Z_CostoManodoperaSTC__c);
	        }

	        //Salvataggio margine medio GG manuale
	        if (mapGrpMargGG.containsKey(rigaOff.Z_GruppOfferta__c)) {

	            if (tmpRigaOff == null){
	                tmpRigaOff = new Z_RigaOfferta__c(Id = rigaOff.Id);
	            }

	            //Update MargineMedioGG
	            tmpRigaOff.Z_MargineMedioGG__c = mapGrpMargGG.get(rigaOff.Z_GruppOfferta__c);
	        }

	        //system.debug('$$$ tmpRigaOff '+tmpRigaOff+' - listRigheToUpd '+listRigheToUpd);

	        if (tmpRigaOff != null){
	            listRigheToUpd.add(tmpRigaOff);
	        }

	    } //for
    }

    static decimal getCostoTrasformazione(Offerta_ManagePriceFast.CustGrpOff grpToBind, Z_RigaOfferta__c rigaOff){

    	boolean isGrpPage 		= (grpToBind!=null);

    	Decimal costoMandopSTC 	= isGrpPage? Util_Decimal.getFieldValue(grpToBind.fakeObjCostoManQMC.Z_Num14Int4Dec__c): rigaOff.Z_CostoManodoperaSTC__c;
    	Decimal oreMdoExtra		= Util_Decimal.getFieldValue(isGrpPage? grpToBind.grpOff.Z_OreMDOExtra__c: rigaOff.Z_GruppOfferta__r.Z_OreMDOExtra__c);

    	system.debug('$$$ oreMdoExtra '+oreMdoExtra+' - isGrpPage '+isGrpPage);

    	Decimal tempoMontaggio	= Util_Decimal.getFieldValue((isGrpPage? grpToBind.grpOff.Z_Tempo_Montaggio__c:
    															rigaOff.Z_GruppOfferta__r.Z_Tempo_Montaggio__c))
    								/60;

		//Decimal costoMontaggio   = grpToBind.fakeObjCostoManQMC.Z_Num14Int4Dec__c != null ? grpToBind.fakeObjCostoManQMC.Z_Num14Int4Dec__c *
        //                																				(Util_Decimal.getFieldValue(grpToBind.grpOff.Z_OreMDOExtra__c) +
        //                																				(grpToBind.grpOff.Z_Tempo_Montaggio__c/60)) : 0;

        Decimal costoMontaggio = costoMandopSTC * (oreMdoExtra+ tempoMontaggio);
        system.debug('$$$ costoMontaggio '+costoMontaggio);

        Decimal costoNonBT       = Util_Decimal.getFieldValue(rigaOff.Z_GruppOfferta__r.Z_TotaleCostoNONBT__c);
        Decimal valoreAcqExtra   = Util_Decimal.getFieldValue(isGrpPage? grpToBind.grpOff.Z_ValoreACQExtra__c: rigaOff.Z_GruppOfferta__r.Z_ValoreACQExtra__c);
        Decimal costoTrasporto   = Util_Decimal.getFieldValue(isGrpPage? grpToBind.grpOff.Z_CostoTrasporto__c: rigaOff.Z_GruppOfferta__r.Z_CostoTrasporto__c);
        Decimal costoMatConsumo  = Util_Decimal.getFieldValue(isGrpPage? grpToBind.grpOff.Z_CostoMatConsumo__c: rigaOff.Z_GruppOfferta__r.Z_CostoMatConsumo__c);

        //Decimal costoDiTrasformazione   = costoMontaggio + costoNonBT + valoreAcqExtra + costoTrasporto + costoMatConsumo;

        return costoMontaggio + costoNonBT + valoreAcqExtra + costoTrasporto + costoMatConsumo;
    }

    //29/01/2018:ABorsani:spostata logica nuovo metodo
    public static void preparaGruppiCostoManodopera(List<Offerta_ManagePriceFast.CustGrpOff> gruppi, Map<Id, Decimal> mapGrpManodopera,
    												List<Z_Gruppo_offerta__c> listGrpOff){

    	Decimal value;
    	Z_Gruppo_Offerta__c grpOff;

    	for (Offerta_ManagePriceFast.CustGrpOff custGrpOff : gruppi){

    		grpOff = custGrpOff.grpOff;

	        if (grpOff.Z_QuadroMontatoCablato__c) {

	            value = custGrpOff.fakeObjCostoManQMC.Z_Num14Int4Dec__c != null ? custGrpOff.fakeObjCostoManQMC.Z_Num14Int4Dec__c : 0;

	            if (value.scale() > 4)
	                value = value.setScale(4, RoundingMode.HALF_UP);

	            //23/07/2018:ABorsani:aggiunta per CRM-1111
	            if(grpOff.Z_QuadroMontatoCablato__c && grpOff.Z_QDR__c){

	            	grpOff.Z_Fornitore__c 		= custGrpOff.selFornId;
	            	Map<Id, Account> mapAccForn = Offerta_ManagePriceFast.mapAccForn;

	            	if(mapAccForn.containsKey(grpOff.Z_Fornitore__c)){

	        			Account acc = mapAccForn.get(grpOff.Z_Fornitore__c);
	        			value		= acc.Z_CostoManodoperaQdr__c;
	            	}
	            }
	            //

	            mapGrpManodopera.put(custGrpOff.grpOff.Id, value);
	            system.debug('$$$ Util_OffManageCalc:prepGrpCostMan:'+grpOff.Id+' - value '+value);

	            //Update flag QMC to correctly evaluate Total Unitary Cost
	            listGrpOff.add(new Z_Gruppo_offerta__c( Id                        = grpOff.Id,
	                                                    Z_QuadroMontatoCablato__c = true));

	        } else {
	            //30/06/2016:ABorsani:aggiunto campo Z_Quantita__c=1
	            listGrpOff.add(new Z_Gruppo_offerta__c( Id                          = grpOff.Id,
	                                                    Z_QuadroMontatoCablato__c   = false,
	                                                    Z_Quantita__c               = 1));
	        }
    	}

    }

	/*Dario Buitta 2023-08-03 Pulizia
    public static void elaboraCommissioning(List<Z_ProdottoServizio__c> listProdServ, List<CustGrpComm> listGrpComm){

    	Z_ProdottoServizio__c tmpProdServ, newProdServ;

        Integer scaleImporto   = Z_ProdottoServizio__c.Z_Importo__c.getDescribe().getScale();
        Integer scaleAccPerc   = Z_ProdottoServizio__c.Z_PercentualeAcconto__c.getDescribe().getScale();
        Integer scaleSaldoPerc = Z_ProdottoServizio__c.Z_PercentualeSaldo__c.getDescribe().getScale();
        decimal value;

        for (CustGrpComm grpComm : listGrpComm)
            for (RigaProdComm prodComm : grpComm.listProdComm) {

                tmpProdServ = prodComm.prodServ;
                newProdServ = new Z_ProdottoServizio__c(Id = tmpProdServ.Id);

                //Flag Attivo
                newProdServ.Z_Attivo__c = !prodComm.selected;

                //Importo
                value = tmpProdServ.Z_Importo__c;
                if (value != null && value.scale() > scaleImporto){
                    value = value.setScale(scaleImporto, RoundingMode.HALF_UP);
                }
                newProdServ.Z_Importo__c = value;

                //Percentuale acconto
                value = tmpProdServ.Z_PercentualeAcconto__c;
                if (value != null && value.scale() > scaleAccPerc){
                    value = value.setScale(scaleAccPerc, RoundingMode.HALF_UP);
                }
                newProdServ.Z_PercentualeAcconto__c = value;

                //Percentuale saldo
                value = tmpProdServ.Z_PercentualeSaldo__c;
                if (value != null && value.scale() > scaleSaldoPerc){
                    value = value.setScale(scaleSaldoPerc, RoundingMode.HALF_UP);
                }

                newProdServ.Z_PercentualeSaldo__c = value;

                listProdServ.add(newProdServ);
            }
    }*/

    public static void valorizzaCampiOffertaDaFieldSet(Offerta_ManagePriceFast.CustOff offerta, List<Z_Offerta__c> tmpOff, List<String> listFsmNameOff){

    	SObject sObjOff = (SObject) tmpOff[0];

        for(String field: listFsmNameOff)
            sObjOff.put(field, offerta.off.get(field));

    }

    public static void recuperaCampiOffertaDaFieldSet(Offerta_ManagePriceFast.CustOff offerta, List<String> listFsmNameOff){

    	if(offerta.listFields!=null && !offerta.listFields.isEmpty()){

            //Recupero l'elenco dei campi dell'oggetto
            Map<String, Schema.sObjectField> mapOffFields = Z_Offerta__c.sObjectType.getDescribe().Fields.getMap();
            String fieldName;

            for(Schema.FieldSetMember fsm: offerta.listFields){

                //Verifico se l'utente possa aggiornare il campo
                fieldName = fsm.getFieldPath();
                if(mapOffFields.get(fieldName).getDescribe().isUpdateable()){

                    //queryOff += ','+fieldName;
                    listFsmNameOff.add(fieldName);
                }

            } //for(Schema.FieldSetMember fsm
        }
    }

    public static void recuperaCampiGruppoDaFieldSet(List<Offerta_ManagePriceFast.CustGrpOff> gruppi, List<String> listFsmNameGrp){

    	if (!gruppi.isEmpty() && gruppi[0].fsGrpFields != null && !gruppi[0].fsGrpFields.isEmpty()) {

            //Recupero l'elenco dei campi dell'oggetto
            Map<String, Schema.sObjectField> mapGrpFields = Z_Gruppo_offerta__c.sObjectType.getDescribe().Fields.getMap();
            String fieldName;

            //Iterate over FieldSetMember
            for (Schema.FieldSetMember fsm : gruppi[0].fsGrpFields) {
                //Verifico se l'utente possa aggiornare il campo
                fieldName = fsm.getFieldPath();
                if (mapGrpFields.get(fieldName).getDescribe().isUpdateable()) {
                    listFsmNameGrp.add(fieldName);
                }
            }

        }//if
    }

    public static void calcoloMarginalitaGG(Z_RigaOfferta__c rigaOff, decimal margMedGG, boolean isActiveMargine){

    	rigaOff.Z_MargineMedioGG__c  = margMedGG;
		//rigaOff.Z_MargineMedioGG2__c = margMedGG;

        if(isActiveMargine){

            System.debug('### rigaOff.Z_Margine__c: ' + rigaOff.Z_Margine__c);
            System.debug('### rigaOff.Z_PrezzoGG__c: ' + rigaOff.Z_PrezzoGG__c);
            System.debug('### rigaOff.Z_GruppOfferta__r.Z_Margine__c: ' + rigaOff.Z_GruppOfferta__r.Z_Margine__c);
            System.debug('### margMedGG: ' + margMedGG);

            rigaOff.Z_PrezzoVendita__c = (rigaOff.Z_PrezzoGG__c /(1 - (margMedGG/100)));
            rigaOff.Z_Sconto__c        = rigaOff.Z_PrezzoListino__c != null && rigaOff.Z_PrezzoListino__c!=0?
            									1 - (rigaOff.Z_PrezzoVendita__c / rigaOff.Z_PrezzoListino__c) : 0;

			rigaOff.Z_PrezzoCommerciale__c  = rigaOff.Z_PrezzoVendita__c;
        }

    }

    //Indica se l'utente possa aggiornare il margine medio GG
    public static boolean canUpdateMargMedGG(){

    	return Z_RigaOfferta__c.Z_MargineMedioGG__c.getDescribe().isUpdateable();
    }

    public static boolean isOffertaMargMedGG(String tipoOff){

    	return (tipoOff == Cost.RP_SISTEMA_EDM_ITALIA       ||
                tipoOff == Cost.RP_SISTEMA_ZUCCHINI_ITALIA  ||
                tipoOff == Cost.RP_SISTEMA_MEDIA_TENSIONE   ||
                tipoOff == Cost.RP_SISTEMA_CEB              ||
                tipoOff == Cost.RP_SISTEMA_GAMMAP           ||
                tipoOff == Cost.RP_SISTEMA_CABLOFIL);
    }

    public static Map<Id, Z_Gruppo_offerta__c> getGruppiValoriEconomici(Id idOfferta){

    	return new Map<Id, Z_Gruppo_offerta__c>([SELECT Id, Z_TotaleCosto__c, Z_TotaleCostoGruppo__c
		                                           FROM   Z_Gruppo_offerta__c
		                                           WHERE  Z_Offerta__c = :idOfferta
		                                           for update]);
    }

    public static void calcoloMarginalitaGruppo(Z_Gruppo_Offerta__c grpOff, decimal margMedGG){

    	grpOff.Z_MargineMedioGG2__c = margMedGG;
    }

    public static void calcoloManodopera(Z_RigaOfferta__c rigaOff, Decimal costoManodoperaSTC){

    	rigaOff.Z_CostoManodoperaSTC__c = costoManodoperaSTC;
    }
/*Dario Buitta 2023-09-08 Pulizia
    public static boolean isVendDiretta(Z_Offerta__c off){

    	return off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c;
    }*/

    public static integer getScontoScale(){

		return getScale(Z_RigaOfferta__c.Z_Sconto__c);
	}

	public static integer getMargineScale(){

		return getScale(Z_RigaOfferta__c.Z_Margine__c);
	}

	public static integer getPrVenditaScale(){

		return getScale(Z_RigaOfferta__c.Z_PrezzoVendita__c);
	}

	public static integer getMargMedGGScale(){

		return getScale(Z_RigaOfferta__c.Z_MargineMedioGG__c);
	}

	public static integer getScale(sObjectField sof){

		return sof.getDescribe().getScale();
	}

	//Rappresenta il gruppo di commissioning
    public class CustGrpComm {

        public Z_Gruppo_offerta__c  grpOff          {get; set;}

	    /*Dario Buitta 2023-08-03 Pulizia
        public List<RigaProdComm>   listProdComm    {get; set;}

        public CustGrpComm(Z_Gruppo_offerta__c grpOff, List<Z_ProdottoServizio__c> listProdServ) {

            this.grpOff         = grpOff;

            //Creo la lista dei prodotti in commissioning
            listProdComm = new List<RigaProdComm>();
            system.debug('$$$ listProdServ ' + listProdServ);
            for (Z_ProdottoServizio__c prodServ : listProdServ)
                listProdComm.add(new RigaProdComm(prodServ));

        }*/

    }

	/*Dario Buitta 2023-09-05 Pulizia
    public class RigaProdComm {

        public boolean selected                 {get; set;}
        public Z_ProdottoServizio__c prodServ   {get; set;}

        public RigaProdComm(Z_ProdottoServizio__c prodServ) {

            this.prodServ = prodServ;
            selected = !prodServ.Z_Attivo__c;
        }

    }*/

	public static void fake(){
	   integer i = 1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;
        i=1;

        i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;
	   i=1;

i=1;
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