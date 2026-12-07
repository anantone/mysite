---
layout: post
title:  "MicroCeph How To, 1"
description: "How to enable SSL/TLS for Ceph's RADOS Gateway (RGW) on a single-node MicroCeph install (first draft)."
date:   2026-1-28 03:33:03 +0100
categories: docs
---

_This is the first draft of a how-to written in the context of the Canonical Open Documentation Academy (CODA)._

<div class="rst-doc" id="how-to-enable-ssl-tls-for-ceph-s-rados-gateway-rgw">
<h2 class="title">How to enable SSL/TLS for Ceph's RADOS GateWay (RGW)</h2>
<p>This guide will demonstrate how to set up an SSL/TLS endpoint for accessing a MicroCeph single node installation through the RGW component.</p>
<p>You will need:</p>
<ul class="simple">
<li><p><a class="reference external" href="https://canonical-microceph.readthedocs-hosted.com/latest/tutorial/get-started/">a MicroCeph single node installation</a>. This will have RGW enabled.</p></li>
<li><p><a class="reference external" href="https://www.digitalocean.com/community/tutorials/openssl-essentials-working-with-ssl-certificates-private-keys-and-csrs">a valid TLS certificate</a>. Using one of three main methods (self-signed certificate, Let's Encrypt, external/commercial CA), you will obtain a <span class="docutils literal">domain.key</span> and a <span class="docutils literal">domain.crt</span> file, which we will use below. (If you don't have your own certificate, see Step 0 for a convenient option.)</p></li>
</ul>
<section id="step-0-getting-a-tls-certificate-with-certbot">
<h3>Step 0: Getting a TLS certificate with Certbot</h3>
<section id="install-certbot">
<h4>Install Certbot</h4>
<p>Certbot is a command line utility which makes acquiring and renewing SSL certificates from LetsEncrypt an easy, free and automated process. You can install Certbot with the snap or apt package manager.</p>
<p>To install Certbot with snap:</p>
<p><span class="docutils literal">sudo snap install certbot <span class="pre">--classic</span></span></p>
<p>Or apt:</p>
<p><span class="docutils literal">sudo <span class="pre">apt-get</span> install certbot <span class="pre">python3-certbot-apache</span> <span class="pre">-y</span></span></p>
</section>
<section id="get-a-certificate">
<h4>Get a certificate</h4>
<p>In the following command, replace the placeholders with your domain and valid email address (for certificate renewals).</p>
<pre class="code bash literal-block"><code>sudo<span class="w"> </span>certbot<span class="w"> </span>certonly<span class="w"> </span>--manual<span class="w"> </span><span class="se">\
</span><span class="w">    </span>--preferred-challenges<span class="w"> </span>dns<span class="w"> </span><span class="se">\
</span><span class="w">    </span>-d<span class="w"> </span>s3.yourdomain.com<span class="w"> </span><span class="se">\
</span><span class="w">    </span>-m<span class="w"> </span>your-email&#64;example.com<span class="w"> </span><span class="se">\
</span><span class="w">    </span>--agree-tos</code></pre>
<p>You will be asked to set a DNS record in order to verify ownership of your domain.</p>
<pre class="code text literal-block"><code>Please deploy a DNS TXT record under the name:

_acme-challenge.s3.yourdomain.com.

with the following value:

MKc2mNJmrOuZ5-6zcxnD3NUCb_0w_mRG8bOPIA8K66w</code></pre>
<p>Your certificate should be automatically issued and downloaded.</p>
</section>
</section>
<section id="step-1-disabling-rgw">
<h3>Step 1: Disabling RGW</h3>
<p>If you try enabling RGW when it is already enabled, you will get the following error:</p>
<pre class="code bash literal-block"><code>Error:<span class="w"> </span>failed<span class="w"> </span>placing<span class="w"> </span>service<span class="w"> </span>rgw:<span class="w"> </span>host<span class="w"> </span>failed<span class="w"> </span>hospitality<span class="w"> </span>checks<span class="w">
</span><span class="k">for</span><span class="w"> </span>rgw<span class="w"> </span>enablement:<span class="w"> </span>rgw<span class="w"> </span>service<span class="w"> </span>already<span class="w"> </span>active<span class="w"> </span>on<span class="w"> </span>host<span class="sb">`</span></code></pre>
<p>So, if you followed the above guide to set up your MicroCeph node, you first need to run:</p>
<pre class="code bash literal-block"><code>sudo<span class="w"> </span>microceph<span class="w"> </span>disable<span class="w"> </span>rgw</code></pre>
</section>
<section id="step-2-enabling-rgw-with-your-certificate">
<h3>Step 2: Enabling RGW with your certificate</h3>
<p>The <span class="docutils literal">enable</span> command expects the actual base 64 certificate and key, not just the file path. This can be done with the following command, where you will need to substitute the actual path to your certificate and key.</p>
<pre class="code bash literal-block"><code>sudo<span class="w"> </span>microceph<span class="w"> </span><span class="nb">enable</span><span class="w"> </span>rgw<span class="w"> </span><span class="se">\
</span>--ssl-certificate<span class="w"> </span><span class="s2">&quot;</span><span class="k">$(</span>base64<span class="w"> </span>-w0<span class="w"> </span>./domain.crt<span class="k">)</span><span class="s2">&quot;</span><span class="w"> </span><span class="se">\
</span>--ssl-private-key<span class="w"> </span><span class="s2">&quot;</span><span class="k">$(</span>base64<span class="w"> </span>-w0<span class="w"> </span>./domain.key<span class="k">)</span><span class="s2">&quot;</span></code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If you used Let's Encrypt to obtain your certificate, the paths may look like <span class="docutils literal">/etc/letsencrypt/live/s3.yourdomain.com/fullchain.pem</span> for the certificate and <span class="docutils literal">/etc/letsencrypt/live/s3.yourdomain.com/privkey.pem</span> for the key.</p>
</aside>
<p>If your port 443 is already in use, you can specify a different SSL port:</p>
<pre class="code bash literal-block"><code>sudo<span class="w"> </span>microceph<span class="w"> </span><span class="nb">enable</span><span class="w"> </span>rgw<span class="w"> </span><span class="se">\
</span>--ssl-port<span class="w"> </span><span class="m">7443</span><span class="w"> </span><span class="se">\
</span>--ssl-certificate<span class="w"> </span><span class="s2">&quot;</span><span class="k">$(</span>base64<span class="w"> </span>-w0<span class="w"> </span>./domain.crt<span class="k">)</span><span class="s2">&quot;</span><span class="w"> </span><span class="se">\
</span>--ssl-private-key<span class="w"> </span><span class="s2">&quot;</span><span class="k">$(</span>base64<span class="w"> </span>-w0<span class="w"> </span>./domain.key<span class="k">)</span><span class="s2">&quot;</span></code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If you use a different port number, you will need to include it when accessing your endpoint: in this example, connect to <span class="docutils literal"><span class="pre">https://s3.yourdomain.com:7443</span></span></p>
</aside>
</section>
<section id="step-3-optional-verifying-the-configuration">
<h3>Step 3 (optional): Verifying the configuration</h3>
<p>You can check your configuration with the following command: <span class="docutils literal">cat /var/snap/microceph/current/conf/radosgw.conf</span></p>
<p>The output should be similar to this, with your own IP address and port number:</p>
<pre class="code text literal-block"><code># Generated by MicroCeph, DO NOT EDIT.
[global]
mon host = [IP ADDRESS]
run dir = /var/snap/microceph/1601/run
auth allow insecure global id reclaim = false

[client.radosgw.gateway]
rgw init timeout = 1200
rgw frontends = beast ssl_port=7443 ssl_certificate=/var/snap/microceph/    common/server.crt ssl_private_key=/var/snap/microceph/common/server.key</code></pre>
</section>
<section id="step-4-connecting-to-your-endpoint">
<h3>Step 4: Connecting to your endpoint</h3>
<p>You can now use your chosen domain name to access your S3 endpoint through https.</p>
<pre class="code bash literal-block"><code>$ curl<span class="w"> </span>https://s3.yourdomain.com:7443<span class="w">
</span>&lt;?xml<span class="w"> </span><span class="nv">version</span><span class="o">=</span><span class="s2">&quot;1.0&quot;</span><span class="w"> </span><span class="nv">encoding</span><span class="o">=</span><span class="s2">&quot;UTF-8&quot;</span>?&gt;&lt;ListAllMyBucketsResult<span class="w"> </span><span class="nv">xmlns</span><span class="o">=</span><span class="s2">&quot;http://s3.amazonaws.com/doc/2006-03-01/&quot;</span>&gt;&lt;Owner&gt;&lt;ID&gt;anonymous&lt;/ID&gt;&lt;/Owner&gt;&lt;Buckets&gt;&lt;/Buckets&gt;&lt;/ListAllMyBucketsResult&gt;#</code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If your certificate is self-signed, you may get a browser warning. This is okay to bypass, but we recommend using Certbot to obtain a signed certificate from Let's Encrypt.</p>
</aside>
</section>
</div>
