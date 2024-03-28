/**
*   Author:         Andrea Borsani
*   Created date:  21/11/2012
*   Description:    Contains methods invoked from the trigger on Z_RigaOfferta__c object
*
*   Test classes:  Test_RigaOfferta
*
**/
public class RigaOfferta {

    static final String CLASS_NAME = RigaOfferta.class.getName();
    
    public static boolean AI1Run = true;
    public static boolean BI1Run = true;
    public static boolean AU1Run = true;
    public static boolean BU1Run = true;

    public static void costoLotti(List<Z_RigaOfferta__c> listRigaOff, Map<Id,Z_RigaOfferta__c> mapOld){
        Set<Id> setPrevId = new Set<Id>();
        Set<Id> setProdId = new Set<Id>();
        Map<Id,Z_Offerta__c> mapPrev = new Map<Id,Z_Offerta__c>();
        Map<Id,Product2> mapProd = new Map<Id,Product2>();
        List<Z_Offerta__c> listPrev = new List<Z_Offerta__c>();
        List<Product2> listProd = new List<Product2>();
        List<Z_RigaOfferta__c> list2Upd = new List<Z_RigaOfferta__c>();
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            if(string.isNotBlank(myRiga.Z_Offerta__c)){setPrevId.add(myRiga.Z_Offerta__c);}
            if(string.isNotBlank(myRiga.Z_Prodotto__c)){setProdId.add(myRiga.Z_Prodotto__c);}
        }
        if(!setPrevId.isEmpty()){
            listPrev = [SELECT Id,Z_Tipo__c FROM Z_Offerta__c WHERE Id IN: setPrevId];
        }
        if(!setProdId.isEmpty()){
            listProd = [SELECT Id,Z_ArticoloSpeciale__c FROM Product2 WHERE Id IN: setProdId];
        }
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            for(Z_Offerta__c myOfferta :listPrev){
                if(myRiga.Z_Offerta__c == myOfferta.Id){mapPrev.put(myRiga.Id,myOfferta);}
            }
        }
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            for(Product2 myProduct :listProd){
                if(myRiga.Z_Prodotto__c == myProduct.Id){mapProd.put(myRiga.Id,myProduct);}
            }
        }
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            if(string.isNotBlank(myRiga.Z_Prodotto__c) && mapProd.get(myRiga.Id).Z_ArticoloSpeciale__c && mapPrev.get(myRiga.Id).Z_Tipo__c == 'Ceb quadri speciali'){
                if(mapOld==null || (mapOld!=null && myRiga.Z_Costo__c!=mapOld.get(myRiga.Id).Z_Costo__c)){
                    if(mapOld==null && myRiga.Z_CostoLotto1__c!=0 && myRiga.Z_CostoLotto1__c!=null){
                        myRiga.Z_DataRifCostoPriLotto1__c = datetime.now();
                    }
                    else if(mapOld==null && (myRiga.Z_CostoLotto1__c==0 || myRiga.Z_CostoLotto1__c==null)){
                        myRiga.Z_DataRifCostoPriLotto1__c = null;
                    }
                    else if(mapOld!=null && myRiga.Z_CostoLotto1__c!=mapOld.get(myRiga.Id).Z_CostoLotto1__c && (myRiga.Z_CostoLotto1__c==0 || myRiga.Z_CostoLotto1__c==null)){myRiga.Z_DataRifCostoPriLotto1__c = null;}
                    else if(mapOld!=null && myRiga.Z_CostoLotto1__c!=mapOld.get(myRiga.Id).Z_CostoLotto1__c && myRiga.Z_CostoLotto1__c!=0 && myRiga.Z_CostoLotto1__c!=null){myRiga.Z_DataRifCostoPriLotto1__c = datetime.now();}

                    if(mapOld==null && myRiga.Z_CostoLotto2__c!=0 && myRiga.Z_CostoLotto2__c!=null){
                        myRiga.Z_DataRifCostoPriLotto2__c = datetime.now();
                    }
                    else if(mapOld==null && (myRiga.Z_CostoLotto2__c==0 || myRiga.Z_CostoLotto2__c==null)){
                        myRiga.Z_DataRifCostoPriLotto2__c = null;
                    }
                    else if(mapOld!=null && myRiga.Z_CostoLotto2__c!=mapOld.get(myRiga.Id).Z_CostoLotto2__c && (myRiga.Z_CostoLotto2__c==0 || myRiga.Z_CostoLotto2__c==null)){myRiga.Z_DataRifCostoPriLotto2__c = null;}
                    else if(mapOld!=null && myRiga.Z_CostoLotto2__c!=mapOld.get(myRiga.Id).Z_CostoLotto2__c && myRiga.Z_CostoLotto2__c!=0 && myRiga.Z_CostoLotto2__c!=null){myRiga.Z_DataRifCostoPriLotto2__c = datetime.now();}

                    if(mapOld==null && myRiga.Z_CostoLotto3__c!=0 && myRiga.Z_CostoLotto3__c!=null){
                        myRiga.Z_DataRifCostoPriLotto3__c = datetime.now();
                    }
                    else if(mapOld==null && (myRiga.Z_CostoLotto3__c==0 || myRiga.Z_CostoLotto3__c==null)){
                        myRiga.Z_DataRifCostoPriLotto3__c = null;
                    }
                    else if(mapOld!=null && myRiga.Z_CostoLotto3__c!=mapOld.get(myRiga.Id).Z_CostoLotto3__c && (myRiga.Z_CostoLotto3__c==0 || myRiga.Z_CostoLotto3__c==null)){myRiga.Z_DataRifCostoPriLotto3__c = null;}
                    else if(mapOld!=null && myRiga.Z_CostoLotto3__c!=mapOld.get(myRiga.Id).Z_CostoLotto3__c && myRiga.Z_CostoLotto3__c!=0 && myRiga.Z_CostoLotto3__c!=null){myRiga.Z_DataRifCostoPriLotto3__c = datetime.now();}

                    if(mapOld==null && myRiga.Z_Costo__c!=0 && myRiga.Z_Costo__c!=null){
                        myRiga.Z_DataRifCostoPri__c = datetime.now();
                    }
                    else if(mapOld==null && (myRiga.Z_Costo__c==0 || myRiga.Z_Costo__c==null)){myRiga.Z_DataRifCostoPri__c = null;}
                    else if(mapOld!=null && myRiga.Z_Costo__c!=mapOld.get(myRiga.Id).Z_Costo__c && (myRiga.Z_Costo__c==0 || myRiga.Z_Costo__c==null)){myRiga.Z_DataRifCostoPri__c = null;}
                    else if(mapOld!=null && myRiga.Z_Costo__c!=mapOld.get(myRiga.Id).Z_CostoLotto3__c && myRiga.Z_Costo__c!=0 && myRiga.Z_Costo__c!=null){myRiga.Z_DataRifCostoPri__c = datetime.now();}
                }
            }

        }

    }

    public static void aggiornaPrezzoVendita(List<Z_RigaOfferta__c> listRigaOff, Map<Id,Z_RigaOfferta__c> mapOld){
        //List<User> listCurrentUser = [SELECT Id FROM User WHERE Username LIKE 'bic-external-user@bticino.it%' LIMIT 1];
        /*List<Profile> listProfili = [SELECT Id,Name FROM Profile WHERE Name = 'Z_WS_ADMIN']; //LATRAP 26-09-2019 commentato e spostato controllo sul custom setting Z_IntegrationUser__c
        Boolean isWsUser = false;
        if(!listProfili.isEmpty()){
            isWsUser = (listProfili[0].Id == UserInfo.getProfileId());
        }*/

        String debugPrefix = '### '+CLASS_NAME+'.aggiornaPrezzoVendita ';
        Utility__c utCS = Utility__c.getInstance();
        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        System.debug(debugPrefix+'edit4WS: ricalcola per WS no prezzo netto, sono isIntegrUser? ' + isIntegrUser);
        Boolean atLeast1NPN = false;
        if(isIntegrUser){
            for(Z_RigaOfferta__c riga : listRigaOff){
                if(!riga.Prezzo_Netto__c){
                    atLeast1NPN = true;
                    break;
                }
            }
            //System.debug('LaTrap edit4WS: abbiamo almeno un Prezzo_Netto__c a false? ' + atLeast1NPN);
        }


        if(!isIntegrUser || (isIntegrUser && atLeast1NPN)){
            Set<Id> setPrevId = new Set<Id>();
            Map<Id,Z_Offerta__c> mapPrev = new Map<Id,Z_Offerta__c>();
            List<Z_Offerta__c> listPrev = new List<Z_Offerta__c>();
            List<Z_RigaOfferta__c> list2Upd = new List<Z_RigaOfferta__c>();
            for(Z_RigaOfferta__c myRiga : listRigaOff){
                if(mapOld==null || (mapOld!=null && (mapOld.get(myRiga.Id).Z_Sconto__c != myRiga.Z_Sconto__c || mapOld.get(myRiga.Id).Z_ScontoCommerciale__c != myRiga.Z_ScontoCommerciale__c || mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c != myRiga.Z_PrezzoListinoFisso__c || mapOld.get(myRiga.Id).Z_DimA__c != myRiga.Z_DimA__c || mapOld.get(myRiga.Id).Z_DimB__c != myRiga.Z_DimB__c || mapOld.get(myRiga.Id).Z_DimC__c != myRiga.Z_DimC__c || mapOld.get(myRiga.Id).Z_DimU__c != myRiga.Z_DimU__c || mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c != myRiga.Z_PrezzoUnitarioVariabile__c))){
                    if(string.isNotBlank(myRiga.Z_Offerta__c)){
                        setPrevId.add(myRiga.Z_Offerta__c);
                    }
                }
            }
            if(!setPrevId.isEmpty()){
                listPrev = [SELECT Id,Z_MassLoading__c FROM Z_Offerta__c WHERE Id IN: setPrevId];
            }

            for(Z_RigaOfferta__c myRiga : listRigaOff){
                for(Z_Offerta__c myOfferta :listPrev){
                    if(myRiga.Z_Offerta__c == myOfferta.Id){mapPrev.put(myRiga.Id,myOfferta);}
                }
            }

            for(Z_RigaOfferta__c myRiga : listRigaOff) {
                if(!isIntegrUser || (isIntegrUser && !myRiga.Prezzo_Netto__c)){
                   // System.debug('LaTrap edit4WS: abbiamo almeno un Prezzo_Netto__c a false  e isIntegrUser ' + isIntegrUser);
                    Boolean bModificato = false;
                    Decimal sconto = 1;
                    Decimal scontoComm = 1;
                    Decimal prezzoFisso = 0;
                    Decimal dimA = 0;
                    Decimal dimB = 0;
                    Decimal dimC = 0;
                    Decimal dimU = 0;
                    Decimal prezzoUnitario = 0;
                    if (myRiga.Z_Sconto__c != null) sconto = 1 - (myRiga.Z_Sconto__c / 100);
                    if (myRiga.Z_ScontoCommerciale__c != null) scontoComm = 1 - (myRiga.Z_ScontoCommerciale__c / 100);
                    if (myRiga.Z_PrezzoListinoFisso__c != null) prezzoFisso = myRiga.Z_PrezzoListinoFisso__c;
                    if (myRiga.Z_DimA__c != null) dimA = myRiga.Z_DimA__c;
                    if (myRiga.Z_DimB__c != null) dimB = myRiga.Z_DimB__c;
                    if (myRiga.Z_DimC__c != null) dimC = myRiga.Z_DimC__c;
                    if (myRiga.Z_DimU__c != null) dimU = myRiga.Z_DimU__c;
                    if (myRiga.Z_PrezzoUnitarioVariabile__c != null) prezzoUnitario = myRiga.Z_PrezzoUnitarioVariabile__c;
                    
                    
                   /* System.debug(debugPrefix+'mapOld::'+(mapOld));
                    System.debug(debugPrefix+'myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ::'+(myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ));
                    System.debug(debugPrefix+'mapOld.get(myRiga.Id).Z_Sconto__c ::'+(mapOld.get(myRiga.Id).Z_Sconto__c ));
                    System.debug(debugPrefix+'myRiga.Z_Sconto__c  ::'+myRiga.Z_Sconto__c);
                    System.debug(debugPrefix+'myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c ::'+(myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c ));
                    System.debug(debugPrefix+'myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c::'+(myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c));
                    System.debug(debugPrefix+'myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c::'+(myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c));
                    System.debug(debugPrefix+'myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c::'+(myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c));
                    System.debug(debugPrefix+'myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c::'+(myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c));
                    System.debug(debugPrefix+'myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c::'+(myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c));
                    System.debug(debugPrefix+'myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c::'+(myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c));
                    System.debug(debugPrefix+'myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c::'+(myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c));
                    System.debug(debugPrefix+'myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c::'+(myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c));
                    System.debug(debugPrefix+'myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c::'+(myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c));
                    System.debug(debugPrefix+'myRiga.Z_PrezzoVendita__c::'+(myRiga.Z_PrezzoVendita__c));*/

                    /* 01/03/2024:ABorsani: rolled back for BICSWT-1675 PREVENTIVI - Prezzo netto non viene salvato
                    if (mapPrev.get(myRiga.Id) != null && !(mapPrev.get(myRiga.Id).Z_MassLoading__c) &&
                            ((mapOld == null) || (mapOld != null &&
                                    (myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ||
                                            (myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c && mapOld.get(myRiga.Id).Z_Sconto__c != null) ||
                                            myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c ||
                                            myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c ||
                                            myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c || myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c ||
                                            myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c || myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c ||
                                            myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c || myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c ||
                                            myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c ||
                                            myRiga.Z_PrezzoVendita__c == null ||
                                            myRiga.Z_PrezzoVendita__c == 0)
                            )
                            )
                    ) {
                    */
                    if(mapPrev.get(myRiga.Id) != null && !(mapPrev.get(myRiga.Id).Z_MassLoading__c) &&
                        ((mapOld == null) ||
                         (mapOld != null &&
                            (   myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ||
                                myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c ||
                                myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c ||
                                myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c ||
                                myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c ||
                                myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c ||
                                myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c ||
                                myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c ||
                                myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c ||
                                myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c ||
                                myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c ||
                                myRiga.Z_PrezzoVendita__c == null ||
                                myRiga.Z_PrezzoVendita__c == 0
                            )
                         )
                        )
                    ){
                    //
                       /* System.debug(debugPrefix+'mapPrev.get(myRiga.Id) != null::'+(mapPrev.get(myRiga.Id) != null));
                        System.debug(debugPrefix+'mapPrev.get(myRiga.Id).Z_MassLoading__c::'+(mapPrev.get(myRiga.Id).Z_MassLoading__c));
                        System.debug(debugPrefix+'mapOld::'+(mapOld));
                        System.debug(debugPrefix+'myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ::'+(myRiga.Z_PrezzoListinoFisso__c != mapOld.get(myRiga.Id).Z_PrezzoListinoFisso__c ));
                        System.debug(debugPrefix+'mapOld.get(myRiga.Id).Z_Sconto__c ::'+(mapOld.get(myRiga.Id).Z_Sconto__c ));
                        System.debug(debugPrefix+'myRiga.Z_Sconto__c  ::'+myRiga.Z_Sconto__c);
                        System.debug(debugPrefix+'myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c ::'+(myRiga.Z_Sconto__c != mapOld.get(myRiga.Id).Z_Sconto__c ));
                        System.debug(debugPrefix+'myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c::'+(myRiga.Z_ScontoCommerciale__c != mapOld.get(myRiga.Id).Z_ScontoCommerciale__c));
                        System.debug(debugPrefix+'myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c::'+(myRiga.Z_PrezzoUnitarioVariabile__c != mapOld.get(myRiga.Id).Z_PrezzoUnitarioVariabile__c));
                        System.debug(debugPrefix+'myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c::'+(myRiga.Z_DimA__c != mapOld.get(myRiga.Id).Z_DimA__c));
                        System.debug(debugPrefix+'myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c::'+(myRiga.Z_DimB__c != mapOld.get(myRiga.Id).Z_DimB__c));
                        System.debug(debugPrefix+'myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c::'+(myRiga.Z_DimC__c != mapOld.get(myRiga.Id).Z_DimC__c));
                        System.debug(debugPrefix+'myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c::'+(myRiga.Z_DimU__c != mapOld.get(myRiga.Id).Z_DimU__c));
                        System.debug(debugPrefix+'myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c::'+(myRiga.Z_NON_BT_LG__c != mapOld.get(myRiga.Id).Z_NON_BT_LG__c));
                        System.debug(debugPrefix+'myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c::'+(myRiga.Z_Marchio__c != mapOld.get(myRiga.Id).Z_Marchio__c));
                        System.debug(debugPrefix+'myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c::'+(myRiga.Z_TempoMontaggio__c != mapOld.get(myRiga.Id).Z_TempoMontaggio__c));
                        System.debug(debugPrefix+'myRiga.Z_PrezzoVendita__c::'+(myRiga.Z_PrezzoVendita__c));
                        
                        System.debug(debugPrefix+'sconto::'+sconto);
                        System.debug(debugPrefix+'prezzoFisso::'+prezzoFisso);
                        System.debug(debugPrefix+'dimA::'+dimA);
                        System.debug(debugPrefix+'dimB::'+dimB);
                        System.debug(debugPrefix+'dimC::'+dimC);
                        System.debug(debugPrefix+'dimU::'+dimU);
                        System.debug(debugPrefix+'prezzoUnitario::'+prezzoUnitario);*/

                        myRiga.Z_PrezzoVendita__c = sconto * (prezzoFisso + (dimA + dimB + dimC + dimU) * prezzoUnitario / 1000);

                        if (mapOld != null && mapOld.get(myRiga.Id).Z_PrezzoVendita__c != myRiga.Z_PrezzoVendita__c && myRiga.Z_PrezzoVendita__c > 0) {
                            myRiga.Z_PrezzoCommerciale__c = myRiga.Z_PrezzoVendita__c;
                            myRiga.Z_ScontoCommerciale__c = myRiga.Z_Sconto__c;
                        } else {
                            myRiga.Z_PrezzoCommerciale__c = scontoComm * (prezzoFisso + (dimA + dimB + dimC + dimU) * prezzoUnitario / 1000);

                        }

                        bModificato = true;
                    }
                    //if(bModificato){list2Upd.add(myCurrentRiga);}
                }
            }
            //if(!list2Upd.isEmpty()){update list2Upd;}
        }//WS_ADMIN
    }

    public static void cambioProdotto(List<Z_RigaOfferta__c> listRigaOff, Map<Id,Z_RigaOfferta__c> mapOld){
        Set<Id> setPrevId = new Set<Id>();
        Set<Id> setProdId = new Set<Id>();
        Map<Id,Z_Offerta__c> mapPrev = new Map<Id,Z_Offerta__c>();
        Map<Id,Product2> mapProd = new Map<Id,Product2>();
        Map<Id,Product2> mapProdotti = new Map<Id,Product2>();
        List<Z_Offerta__c> listPrev = new List<Z_Offerta__c>();
        List<Product2> listProd = new List<Product2>();
        List<Z_RigaOfferta__c> list2Upd = new List<Z_RigaOfferta__c>();


        for(Z_RigaOfferta__c myRiga : listRigaOff){

            if(string.isNotBlank(myRiga.Z_Offerta__c)){setPrevId.add(myRiga.Z_Offerta__c);}
            if(string.isNotBlank(myRiga.Z_Prodotto__c)){setProdId.add(myRiga.Z_Prodotto__c);}
        }

        if(!setPrevId.isEmpty()){
            listPrev = [SELECT Id,Z_MassLoading__c,Z_Variante_Quadri__c,Z_Tipo__c,Z_MargMedGGFTC__c/* // BICSWITCHON aggiungere HW  ,Opportunity__r.Vendita_Diretta__c*/ FROM Z_Offerta__c WHERE Id IN: setPrevId];
        }
        if(!setProdId.isEmpty()){
            listProd = [SELECT Id,Z_TempoMontaggio__c,Z_Quantit_confezione__c, Z_QtaMinAcq__c, Name, Z_Marchio__c,Z_NON_BT_LG__c,Family,Z_Sottogruppo__r.Z_ScontoBase__c,Z_Sottogruppo__r.Z_ScontoGGMedio__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Costo_PDB_Group__c FROM Product2 WHERE Id IN: setProdId];
        }
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            for(Z_Offerta__c myOfferta :listPrev){
                if(myRiga.Z_Offerta__c == myOfferta.Id){mapPrev.put(myRiga.Id,myOfferta);}
            }
        }
        for(Z_RigaOfferta__c myRiga : listRigaOff){
            for(Product2 myProduct :listProd){
                if(myRiga.Z_Prodotto__c == myProduct.Id){mapProd.put(myRiga.Id,myProduct);}
            }
        }

        for(Product2 myProduct :listProd){
            mapProdotti.put(myProduct.Id,myProduct);
        }

        List<Z_Offerta__c> offs = [select id, Z_Listino__r.Z_Catalogo_Estero__c  from Z_Offerta__c where id in:setPrevId ];
        Map<Id,Boolean> prevEsteroMap = new Map<Id,Boolean>();
        for(Z_Offerta__c off: offs){
            prevEsteroMap.put(off.Id,off.Z_Listino__r.Z_Catalogo_Estero__c);
        }



        for(Z_RigaOfferta__c myRiga : listRigaOff){
            //Z_RigaOfferta__c myCurrentRiga = new Z_RigaOfferta__c();
            //myCurrentRiga.Id = myRiga.Id;
            Boolean bModificato = false;
            if(
                ((mapOld==null && string.isNotBlank(myRiga.Z_Prodotto__c)) || (mapOld!=null && myRiga.Z_Prodotto__c!=mapOld.get(myRiga.Id).Z_Prodotto__c) && string.isNotBlank(myRiga.Z_Prodotto__c)) &&
                mapProdotti.containsKey(myRiga.Z_Prodotto__c)
            ){



                //system.debug('LaTrapEst catalogo estero? ' + prevEsteroMap.get(myRiga.Z_offerta__c));


                if(String.isBlank(myRiga.Z_Descrizione__c))
                    myRiga.Z_Descrizione__c  = mapProdotti.get(myRiga.Z_Prodotto__c).Name;bModificato = true;

                if(prevEsteroMap.get(myRiga.Z_offerta__c)){
                    myRiga.Z_QtaMinAcq__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_QtaMinAcq__c;
                } else {
                    myRiga.Z_QtaMinAcq__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Quantit_confezione__c;
                }
                 bModificato = true;

                if(myRiga.Z_Costo__c==null)
                    myRiga.Z_Costo__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Costo_produzione__c;bModificato = true;//costo del prodotto
                myRiga.Z_Costo_PDB__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_CostoPDB__c;bModificato = true;//costo del prodotto
                myRiga.Z_Costo_PDB_Group__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Costo_PDB_Group__c;bModificato = true;//costo del prodotto
                //myRiga.Z_Marchio__c = mapProd.get(myRiga.Id).Z_Marchio__c;bModificato = true;
                myRiga.Z_Marchio__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Marchio__c;bModificato = true;
                //myRiga.Z_ProductFamily__c = mapProd.get(myRiga.Id).Family;bModificato = true;
                myRiga.Z_ProductFamily__c = mapProdotti.get(myRiga.Z_Prodotto__c).Family;bModificato = true;
                //myRiga.Z_ScontoBase__c = mapProd.get(myRiga.Id).Z_Sottogruppo__r.Z_ScontoBase__c;bModificato = true;
                myRiga.Z_ScontoBase__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Sottogruppo__r.Z_ScontoBase__c;bModificato = true;
                //myRiga.Z_ScontoMedioGG__c = mapProd.get(myRiga.Id).Z_Sottogruppo__r.Z_ScontoGGMedio__c;bModificato = true;
                myRiga.Z_ScontoMedioGG__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_Sottogruppo__r.Z_ScontoGGMedio__c;bModificato = true;
                //myRiga.Z_TempoMontaggio__c = mapProd.get(myRiga.Id).Z_TempoMontaggio__c;bModificato = true;
                myRiga.Z_TempoMontaggio__c = mapProdotti.get(myRiga.Z_Prodotto__c).Z_TempoMontaggio__c;bModificato = true;
                //if(mapProd.get(myRiga.Id).Z_NON_BT_LG__c){myRiga.Z_NON_BT_LG__c='Si';bModificato = true;}else{myRiga.Z_NON_BT_LG__c='No';bModificato = true;}
                if(mapProdotti.get(myRiga.Z_Prodotto__c).Z_NON_BT_LG__c){
                    myRiga.Z_NON_BT_LG__c='Si';bModificato = true;
                }
                else{
                    myRiga.Z_NON_BT_LG__c='No';bModificato = true;
                    }
                if(!(mapOld==null && mapPrev.get(myRiga.Id).Z_Variante_Quadri__c)){
                    if(mapPrev.get(myRiga.Id).Z_Tipo__c == 'Ceb quadri speciali'){
                        myRiga.Z_MargineMedioGG__c=mapPrev.get(myRiga.Id).Z_MargMedGGFTC__c;bModificato = true;
                    }
                    else if(mapPrev.get(myRiga.Id).Z_Tipo__c == 'Catalogo Estero'){myRiga.Z_MargineMedioGG__c=15;bModificato = true;}
                    else{

                        Decimal scontoBase = 0;
                        Decimal listinoGG = 0;
                        Decimal scontoMedioGG = 0;

                        Decimal prezzoListinoFisso = 0;
                        Decimal dimA = 0;
                        Decimal dimB = 0;
                        Decimal dimC = 0;
                        Decimal dimU = 0;
                        Decimal prezzoUnitVar = 0;
                        Decimal prezzoListinoStandard = 0;
                        Decimal listinoGGFisso = 0;
                        Decimal listinoGGVar = 0;
                        if(myRiga.Z_ListinoGG_Fisso__c!=null) listinoGGFisso = myRiga.Z_ListinoGG_Fisso__c;
                        if(myRiga.Z_ListinoGG_Var__c!=null) listinoGGVar = myRiga.Z_ListinoGG_Var__c;
                        if(myRiga.Z_PrezzoListinoFisso__c!=null) prezzoListinoFisso = myRiga.Z_PrezzoListinoFisso__c;
                        if(myRiga.Z_DimB__c!=null) dimA = myRiga.Z_DimB__c;
                        if(myRiga.Z_DimB__c!=null) dimB = myRiga.Z_DimB__c;
                        if(myRiga.Z_DimC__c!=null) dimC = myRiga.Z_DimC__c;
                        if(myRiga.Z_DimU__c!=null) dimU = myRiga.Z_DimU__c;
                        if(myRiga.Z_PrezzoUnitarioVariabile__c!=null) prezzoUnitVar = myRiga.Z_PrezzoUnitarioVariabile__c;
                        prezzoListinoStandard = prezzoListinoFisso + (dimA + dimB + dimC + dimU)* prezzoUnitVar/1000;
                        listinoGG = listinoGGFisso + ((dimA + dimB + dimC + dimU)/1000) * listinoGGVar;
                        //if(myRiga.Z_PrezzoListinoStandard__c !=null) prezzoListinoStandard=myRiga.Z_PrezzoListinoStandard__c;
                        //if(myCurrentRiga.Z_ScontoBase__c !=null) scontoBase=(myCurrentRiga.Z_ScontoBase__c/100);
                        if(myRiga.Z_ScontoBase__c !=null) scontoBase=(myRiga.Z_ScontoBase__c/100);
                        //if(myRiga.Z_ListinoGG__c !=null) listinoGG=myRiga.Z_ListinoGG__c;
                        //if(myCurrentRiga.Z_ScontoMedioGG__c !=null) scontoMedioGG=(myCurrentRiga.Z_ScontoMedioGG__c/100);
                        if(myRiga.Z_ScontoMedioGG__c !=null) scontoMedioGG=(myRiga.Z_ScontoMedioGG__c/100);
                        //Z_PrezzoListinoStandard__c = Z_PrezzoListinoFisso__c + (Z_DimA__c + Z_DimB__c + Z_DimC__c + Z_DimU__c)* Z_PrezzoUnitarioVariabile__c/1000
                        //Z_ListinoGG__c = Z_ListinoGG_Fisso__c + ((Z_DimA__c + Z_DimB__c + Z_DimC__c + Z_DimU__c)/1000) * Z_ListinoGG_Var__c;
                        //if(prezzoListinoStandard *(1- scontoBase) >0 && listinoGG * (1- scontoMedioGG )>0){myRiga.Z_MargineMedioGG__c = (1 - ((listinoGG * (1- scontoMedioGG ))/ (prezzoListinoStandard *(1- scontoBase))))*100;bModificato = true;}
                        //else{
                            if(myRiga.Z_MargineMedioGG__c == null && !myRiga.CreatedFromFile__c){myRiga.Z_MargineMedioGG__c = 0;bModificato = true;}//MRicotta	BICSWT-1218 !myRiga.CreatedFromFile__c
                            else{myRiga.Z_MargineMedioGG__c=myRiga.Z_MargineMedioGG__c;bModificato = true;}
                        //}
                    }

                }
                else{
                    myRiga.Z_MargineMedioGG__c=myRiga.Z_MargineMedioGG__c;bModificato = true;
                }
                //if(bModificato){list2Upd.add(myCurrentRiga);}
            }
        }
        //if(!list2Upd.isEmpty()){update list2Upd;}
    }
    //Arrontoda i valori inseriti dalla pagina "Definizione Prezzi"
    public static void initCampi(List<Z_RigaOfferta__c> listRigaOff, Map<Id,Z_RigaOfferta__c> mapOld){

        boolean isInsert = (mapOld==null);
        Z_RigaOfferta__c oldRiga;

        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            if(!isInsert)
                oldRiga = mapOld.get(rigaOff.Id);

            if((isInsert || rigaOff.Z_Costo__c!=oldRiga.Z_Costo__c) && rigaOff.Z_Costo__c!=null && rigaOff.Z_Costo__c.scale()>scaleCosto)
                rigaOff.Z_Costo__c = rigaOff.Z_Costo__c.setScale(scaleCosto, Roundingmode.HALF_UP);

            if((isInsert || rigaOff.Z_CostoUdm__c!=oldRiga.Z_CostoUdm__c) && rigaOff.Z_CostoUdm__c!=null && rigaOff.Z_CostoUdm__c.scale()>scaleCostoUDM)
                rigaOff.Z_CostoUdm__c = rigaOff.Z_CostoUdm__c.setScale(scaleCostoUDM,Roundingmode.HALF_UP);

            if((isInsert || rigaOff.Z_PrezzoListinoFisso__c!=oldRiga.Z_PrezzoListinoFisso__c) && rigaOff.Z_PrezzoListinoFisso__c!=null && rigaOff.Z_PrezzoListinoFisso__c.scale()>scalePrListFisso)
                rigaOff.Z_PrezzoListinoFisso__c = rigaOff.Z_PrezzoListinoFisso__c.setScale(scalePrListFisso,Roundingmode.HALF_UP);

            if((isInsert || rigaOff.Z_PrezzoVendita__c!=oldRiga.Z_PrezzoVendita__c) && rigaOff.Z_PrezzoVendita__c!=null && rigaOff.Z_PrezzoVendita__c.scale()>scalePrVend)
                rigaOff.Z_PrezzoVendita__c = rigaOff.Z_PrezzoVendita__c.setScale(scalePrVend, Roundingmode.HALF_UP);

            if((isInsert || rigaOff.Z_PrezzoCommerciale__c!=oldRiga.Z_PrezzoCommerciale__c) && rigaOff.Z_PrezzoCommerciale__c!=null && rigaOff.Z_PrezzoCommerciale__c.scale()>scalePrComm)
                rigaOff.Z_PrezzoCommerciale__c = rigaOff.Z_PrezzoCommerciale__c.setScale(scalePrComm, Roundingmode.HALF_UP);

            calcolaDataMinimaRifCosti(isInsert, rigaOff, oldRiga);

        } //for(Z_RigaOfferta__c rigaOff:listRigaOff)

    }

    public static void calcolaDataMinimaRifCosti(boolean isInsert, Z_RigaOfferta__c rigaNew, Z_RigaOfferta__c oldRiga){

        Datetime dt;
        boolean isChanged = false;

        dt = (dt==null || (rigaNew.Z_DataRifCostoPri__c!=null && dt> rigaNew.Z_DataRifCostoPri__c)?
              rigaNew.Z_DataRifCostoPri__c: dt);

        dt = (dt==null || (rigaNew.Z_DataRifCostoPriLotto1__c!=null && dt> rigaNew.Z_DataRifCostoPriLotto1__c)?
              rigaNew.Z_DataRifCostoPriLotto1__c: dt);

        dt = (dt==null || (rigaNew.Z_DataRifCostoPriLotto2__c!=null && dt> rigaNew.Z_DataRifCostoPriLotto2__c)?
              rigaNew.Z_DataRifCostoPriLotto2__c: dt);

        dt = (dt==null || (rigaNew.Z_DataRifCostoPriLotto3__c!=null && dt> rigaNew.Z_DataRifCostoPriLotto3__c)?
              rigaNew.Z_DataRifCostoPriLotto3__c: dt);

        rigaNew.Z_DataMinRifCosto__c = dt;
    }


    //07/09/2015:ABorsani:calcolo prezzi per inserimento righe su varianti

    public static void RecuperaPrezziListino2(List<Z_RigaOfferta__c> listNew){
        //Utility__c utCS = Utility__c.getInstance();
        //boolean isIntegrUser = utCs.Z_IntegrationUser__c;
        //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino2::INIZIO');
        //if(isIntegrUser){
        Set<Id> setRigaId = new Set<Id>();
        for(Z_RigaOfferta__c myRiga:listNew){
            //if(myRiga.Importato__c){
                setRigaId.add(myRiga.Id);
            //}
        }
        if(!setRigaId.isEmpty()){
            //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino2::ENTRO');
            UtilPreventivo.calcolaPrezziRighePreventivo(setRigaId);
        }
        //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino2::FINE');
    }
    public static void RecuperaPrezziListino(List<Z_RigaOfferta__c> listNew){

        Utility__c utCS = Utility__c.getInstance();
        boolean isIntegrUser = utCs.Z_IntegrationUser__c;
        //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino::INIZIO');
        //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino::isIntegrUser::'+isIntegrUser);
        if(isIntegrUser){

            //Raggruppamento righe per estrazione listini dall'offerta
            //Map<Id, List<Z_RigaOfferta__c>> mapOff_Righe = new Map<Id, List<Z_RigaOfferta__c>>();
            Set<Id> setOffId = new Set<Id>();
            Set<Id> setIdList= new Set<Id>();
            Set<Id> setIdEstList= new Set<Id>();
            Set<Id> setProdId = new Set<Id>();

            for(Z_RigaOfferta__c rigaOff: listNew){

                //if(!mapOff_Righe.containsKey(rigaOff.Z_Offerta__c))
                //  mapOff_Righe.put(rigaOff.Z_Offerta__c, rigaOff);
                //else
                //  mapOff_Righe.get(rigaOff.Z_Offerta__c).add(rigaOff);

                setOffId.add(rigaOff.Z_Offerta__c);
                setProdId.add(rigaOff.Z_Prodotto__c);
            }

            //Estrazione listini dalle offerte
            Map<Id,Z_Offerta__c> mapOff = new Map<Id,Z_Offerta__c>();
            for(Z_Offerta__c off: [select id, Z_Listino__c,Z_ListinoGG__c, Z_Listino_ID__c, Z_ListinoGG_ID__c
                                   from Z_Offerta__c
                                   where id in :setOffId and Z_Variante_Quadri__c=true]){

                                       mapOff.put(off.Id, off);
                                       setIdList.add(off.Z_Listino_ID__c);
                                       setIdList.add(off.Z_ListinoGG_ID__c);

                                       setIdEstList.add(off.Z_Listino__c);
                                       setIdEstList.add(off.Z_ListinoGG__c);
                                   }

            if(!mapOff.isEmpty()){

                VariabiliStatiche.runVariantiOff = true;

                //Recupero il listino fornitori specificato nel custom setting
                Prodotto__c prodCs = Prodotto__c.getInstance();
                List<sObject> listsObjs = new List<sObject>();
                Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);

                Pricebook2 pbFornit;
                Z_Listino__c estListinoFornit;

                for(sObject sObj: listsObjs)
                    if(sObj instanceOf Pricebook2){

                        pbFornit = (Pricebook2)sObj;
                        setIdList.add(pbFornit.Id);
                    }else
                        if(sObj instanceOf Z_Listino__c){
                            estListinoFornit = (Z_Listino__c) sObj;
                            setIdEstList.add(estListinoFornit.Id);
                        }

                //Estrazione Prodotti e prezzi listini
                Map<Id,Product2> mapProd = new Map<Id,Product2>([Select Id, ProductCode,Z_NON_BT_LG__c,
                                                                 (Select UnitPrice,Pricebook2.Name,Pricebook2Id From PricebookEntries Where Pricebook2Id in :setIdList and isActive=true),
                                                                 (Select Z_PrezzoVariabile__c,Z_Listino__c From Estensioni_prezzi_prodotti__r where Z_Listino__c in :setIdEstList)
                                                                 From Product2 Where Id IN :setProdId]);
                Z_Offerta__c tmpOff;
                Product2 prod;
                List<Z_RigaOfferta__c> listRO = new List<Z_RigaOfferta__c>();

                for(Z_RigaOfferta__c rigaOff: listNew)
                    if(mapOff.containsKey(rigaOff.Z_Offerta__c)){
                        tmpOff = mapOff.get(rigaOff.Z_Offerta__c);
                        //Estrazione prezzi prodotto
                        if(mapProd.containsKey(rigaOff.Z_Prodotto__c)){
                            prod = mapProd.get(rigaOff.Z_Prodotto__c);
                            Offerta_Utils.applicaPrezziListino(prod, rigaOff, tmpOff,(pbFornit!=null?pbFornit.Id:null),(estListinoFornit!=null? estListinoFornit.Id: null));

                        }
                    }
            } //if(!mapOff.isEmpty())
        }
        //system.debug('##MIRKOSIMONE::RigaOffeta.RecuperaPrezziListino::FINE');
    }

    //Effettua i calcoli con i valori provenienti dal flusso della variante
    public static void CalcolaPrezziVariante(List<Z_RigaOfferta__c> listNew){
       // if(VariabiliStatiche.runVariantiOff){



           // VariabiliStatiche.runVariantiOff=false;

            Set<Id> setOffId = new Set<Id>();

            for(Z_RigaOfferta__c rigaOff: listNew)
                setOffId.add(rigaOff.Z_Offerta__c);

            //Estrazione offerte variante
            //LaTrap 20/01/2020 modificata logica, recupero sia le variante quadri che le righe il cui prodotto.family è 99 (è una variante)
            Map<Id,Z_Offerta__c> mapOffVar = new Map<Id,Z_Offerta__c>([select id, Z_Variante_Quadri__c
                                                                       from Z_Offerta__c
                                                                       where id in :setOffId]);

            if(!mapOffVar.isEmpty()){
                Prodotto__c prodCS = Prodotto__c.getInstance();
                String prodottoVariante = prodCS.TipoProdVariante__c; //recupero custom setting della family variante

                List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
                Z_RigaOfferta__c tmpRigaOff;

                //Identificazione righe offerta delle offerte varianti
                for(Z_RigaOfferta__c rigaOff: listNew){

                    Z_offerta__c off = mapOffVar.get(rigaOff.Z_Offerta__c);
                    System.debug('DebugTriggerVar CalcolaPrezziVariante off.Z_Variante_Quadri__c = ' + off.Z_Variante_Quadri__c + ' rigaOff.Z_ProductFamily__c ' + rigaOff.Z_ProductFamily__c);
                    if(off.Z_Variante_Quadri__c || rigaOff.Z_ProductFamily__c == prodottoVariante){
                        tmpRigaOff = rigaOff.clone(true,true);

                        if(!VariabiliStatiche.setIdVarianti.contains(rigaOff.Id)){
                            //Aggiornamento campi prezzi
                            Offerta_Utils.calcolaPrezziVariante(tmpRigaOff);
                            listRigaOff.add(tmpRigaOff);
                            VariabiliStatiche.setIdVarianti.add(rigaOff.Id);
                        }
                    }
                }

                if(!listRigaOff.isEmpty()){
                    update listRigaOff;
                }

            } //if(!mapOffVar.isEmpty())

        //} //if(VariabiliStatiche.runVariantiOff)

    }

    public static integer scaleCosto {

        get{
            if(scaleCosto==null)
                scaleCosto  = Z_RigaOfferta__c.Z_Costo__c.getDescribe().getScale();
            return scaleCosto;
        }
        set;
    }

    public static integer scaleCostoUDM {

        get{
            if(scaleCostoUDM==null)
                scaleCostoUDM       = Z_RigaOfferta__c.Z_CostoUdm__c.getDescribe().getScale();
            return scaleCostoUDM;
        }
        set;
    }

    public static integer scalePrListFisso {

        get{
            if(scalePrListFisso==null){}
            scalePrListFisso    = Z_RigaOfferta__c.Z_PrezzoListinoFisso__c.getDescribe().getScale();
            return scalePrListFisso;
        }
        set;
    }

    public static integer scalePrVend {

        get{
            if(scalePrVend==null)
                scalePrVend = Z_RigaOfferta__c.Z_PrezzoVendita__c.getDescribe().getScale();
            return scalePrVend;
        }
        set;
    }

    public static integer scalePrComm {

        get{
            if(scalePrComm==null)
                scalePrComm = Z_RigaOfferta__c.Z_PrezzoCommerciale__c.getDescribe().getScale();
            return scalePrComm;
        }
        set;
    }
    
    //MRicotta BICSWT-1218
    public static void mergeDuplicateRow(List<Z_RigaOfferta__c> listNew){
        
        List<Id> idGruppi = new List<Id>();
        List<String> codiciProdotto = new List<String>();
        List<Z_RigaOfferta__c> righeToUpdate = new List<Z_RigaOfferta__c>();
        
        //12/12/2023:ABorsani:added for BICSWT-1742: PREVENTIVI - DEFINIZIONE PREZZI PER GRUPPO QUADRO
        Set<Id> setRigheToUpdate = new Set<Id>();
        //
        
        Map<String,Z_RigaOfferta__c> rigaOffertaMap = new Map<String, Z_RigaOfferta__c>();
        for(Z_RigaOfferta__c riga : listNew){
            if(riga.CreatedFromFile__c){
                idGruppi.add(riga.Z_GruppOfferta__c);
                codiciProdotto.add(riga.Z_CodiceProdotto__c);
            }
        }
        
        List<Z_RigaOfferta__c> righeExist = [SELECT Id, Z_GruppOfferta__c, Z_CodiceProdotto__c
                                            FROM    Z_RigaOfferta__c
                                            WHERE   Z_GruppOfferta__c IN :idGruppi AND
                                                    Z_CodiceProdotto__c IN :codiciProdotto AND
                                            (NOT Id IN :listNew)];
        
        for(Z_RigaOfferta__c riga : righeExist){
            String key = riga.Z_GruppOfferta__c + '%%' + riga.Z_CodiceProdotto__c;
            rigaOffertaMap.put(key, riga);
        }
        
        for(Z_RigaOfferta__c riga : listNew) {
            
            if (!riga.CreatedFromFile__c) continue;
            
            String key = riga.Z_GruppOfferta__c + '%%' + riga.Z_CodiceProdotto__c;
            Z_RigaOfferta__c oldRiga = rigaOffertaMap.get(key);
            
            if(oldRiga == null){
                riga.CreatedFromFile__c = false;
                if(riga.Z_MargineMedioGG__c == null) riga.Z_MargineMedioGG__c = 0;
                continue;
            }
            
            oldRiga.Z_Quantity__c = riga.Z_Quantity__c;
            if(riga.Z_Sconto__c != null) oldRiga.Z_Sconto__c = riga.Z_Sconto__c;
            if(riga.Z_MargineMedioGG__c != null) oldRiga.Z_MargineMedioGG__c = riga.Z_MargineMedioGG__c;
            oldRiga.RigaAggiornata__c = true;
            
            //12/12/2023:ABorsani:replaced for BICSWT-1742: PREVENTIVI - DEFINIZIONE PREZZI PER GRUPPO QUADRO
            //righeToUpdate.add(oldRiga);
            if(!setRigheToUpdate.contains(oldRiga.Id)){
                
                setRigheToUpdate.add(oldRiga.Id);
                righeToUpdate.add(oldRiga);
            }
            //
        }
        
        VariabiliStatiche.runTrigger = false;
        update righeToUpdate;
        VariabiliStatiche.runTrigger = true;
        VariabiliStatiche.skipMergeDuplicate = true;
    }

    //MRicotta BICSWT-1218
    public static void deleteDuplicateRow(List<Z_RigaOfferta__c> listNew){
        List<Z_RigaOfferta__c> righeToDelete = new List<Z_RigaOfferta__c>();
        for(Z_RigaOfferta__c riga : listNew){
            if(riga.CreatedFromFile__c){
                righeToDelete.add(new Z_RigaOfferta__c(Id = riga.Id ));
            }
        }

        delete righeToDelete;

        VariabiliStatiche.skipDelete = true;
    }
}