package com.example.demo.security.controllers;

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
    public String showPrivate()
    {
        return "This is a private page!";
    }
}
