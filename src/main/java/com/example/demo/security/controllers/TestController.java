package com.example.demo.security.controllers;

/* ===== Spring ===== */
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class TestController
{
    @GetMapping("/")
    public String showLandingPage()
    {
        return "index";
    }

    @GetMapping("/private")
    public String showPrivate(@AuthenticationPrincipal OidcUser user, Model model)
    {
        model.addAttribute("name", user.getFullName());
        model.addAttribute("oid", user.getSubject());
        return "private";
    }
}
