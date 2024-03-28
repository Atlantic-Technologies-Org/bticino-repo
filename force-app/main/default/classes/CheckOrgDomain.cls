/**
 * Created by gnapoli on 28/09/2020.
 */

public without sharing class CheckOrgDomain {

    @InvocableMethod
    public static List<String> getOrgDomain(){

        List<String> listToReturn = new List<String>();
        listToReturn.add(String.valueOf(Url.getOrgDomainUrl()));

        System.debug('CheckOrgDomain - getOrgDomain - listToReturn: ' + listToReturn);
        System.debug('CheckOrgDomain - getOrgDomain - Url.getOrgDomainUrl(): ' + Url.getOrgDomainUrl());
        return listToReturn;
    }
}