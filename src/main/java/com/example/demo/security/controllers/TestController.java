package com.example.demo.security.controllers;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.web.bind.annotation.GetMapping;
/* ===== Spring ===== */
import org.springframework.web.bind.annotation.RestController;   

@RestController
public class TestController 
{
    @GetMapping("/public")
    public String showPublic()
    {
        return "Welcome to the public page.";
    }

    @GetMapping("/private")
    public String showPrivate(@AuthenticationPrincipal OidcUser user)
    {   
        return "Hello " + user.getFullName() + ". Fetching data with your OID:" + user.getSubject();
    }
}
